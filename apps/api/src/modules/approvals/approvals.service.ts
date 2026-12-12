import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { Problem, problems } from '../../common/problem';
import type { CreateApprovalRequest, DecideApprovalRequest } from '../../contracts';
import type { Approval, ApprovalKind, OrgCode } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Action, Actor, ResourceCtx } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import {
  actorFields,
  CaseAccess,
  evidenceShared,
  isRecipient,
  type Meta,
} from '../cases/case-access.service';
import { personRef } from '../cases/cases.service';
import { LedgerService } from '../ledger/ledger.service';
import { ApprovalPoliciesService } from './approval-policies.service';

/** The step each approval kind unlocks (spec §11.3–11.4). */
const ACTION_OF: Record<ApprovalKind, Action> = {
  TRANSFER: 'custody.initiateTransfer',
  LEGAL_HOLD_SET: 'legalHold.set',
  LEGAL_HOLD_RELEASE: 'legalHold.release',
  DISPOSITION: 'evidence.dispose',
  SEALED_ACCESS: 'evidence.viewContent',
};

type Decision = { userId: string; decision: 'APPROVE' | 'REJECT'; note?: string; at: string };

const decisionsOf = (a: Approval) => a.decisions as unknown as Decision[];
const expired = (a: Approval) =>
  (a.status === 'PENDING' || a.status === 'APPROVED') && a.expiresAt <= new Date();

/**
 * Approval requests (P3.1). Every write goes through the ledger outbox; Postgres mirrors the committed receipt, so a
 * request is never shown as approved before the chaincode says so. The chaincode re-checks every rule (requester
 * cannot decide, nobody counts twice, expiry, approval used once).
 */
@Injectable()
export class ApprovalsService {
  constructor(
    private readonly db: PrismaService,
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
    private readonly ledger: LedgerService,
    private readonly policies: ApprovalPoliciesService,
  ) {}

  async list(actor: Actor, view: 'pending' | 'mine') {
    let rows: Approval[];
    if (view === 'mine') {
      rows = await this.db.approval.findMany({
        where: { requesterId: actor.userId },
        orderBy: { createdAt: 'desc' },
        take: 100,
      });
    } else if (!actor.roles.includes('SUPERVISOR')) {
      rows = [];
    } else {
      rows = (
        await this.db.approval.findMany({
          where: {
            requesterOrg: actor.org,
            status: 'PENDING',
            expiresAt: { gt: new Date() },
            requesterId: { not: actor.userId },
          },
          orderBy: { createdAt: 'asc' },
          take: 100,
        })
      ).filter((a) => !decisionsOf(a).some((d) => d.userId === actor.userId));
    }
    return { items: await this.views(actor, rows) };
  }

  async create(actor: Actor, body: z.infer<typeof CreateApprovalRequest>, meta: Meta) {
    const ev = await this.db.evidence.findUnique({ where: { id: body.evidenceId } });
    if (!ev) throw problems.notFound('Evidence');
    const { ctx: caseCtx } = await this.access.load(actor, ev.caseId);
    const target = { resourceType: 'Evidence', resourceId: ev.id, caseId: ev.caseId };
    if (body.kind === 'TRANSFER' && !body.toOrg)
      throw new Problem(422, 'VALIDATION_FAILED', 'A transfer approval needs toOrg');
    if (body.kind !== 'TRANSFER' && body.toOrg)
      throw new Problem(422, 'VALIDATION_FAILED', 'toOrg is only for transfer approvals');
    const ctx: ResourceCtx = {
      ...caseCtx,
      sharedWithActor: !!caseCtx.sharedWithActor || evidenceShared(actor, ev),
      isOwnCapture: ev.uploadedById === actor.userId,
      isRecipient: isRecipient(actor, ev),
      sensitivity: ev.sensitivity,
      ...(body.toOrg ? { toOrg: body.toOrg as OrgCode } : {}),
    };
    const action = ACTION_OF[body.kind];
    const d = this.access.decide(actor, action, ctx);
    if (d.allow)
      throw new Problem(409, 'NOT_NEEDED', 'No approval needed', 'You can do this step directly.');
    if (d.requires !== 'APPROVAL') await this.access.enforce(actor, action, ctx, target, meta);
    if (!ev.registeredTxId) throw new Problem(409, 'NOT_ON_LEDGER', 'Not on the ledger yet');
    const open = await this.db.approval.findFirst({
      where: {
        evidenceId: ev.id,
        requesterId: actor.userId,
        kind: body.kind,
        ...(body.toOrg ? { toOrg: body.toOrg as OrgCode } : {}),
        status: { in: ['PENDING', 'APPROVED'] },
        expiresAt: { gt: new Date() },
      },
    });
    if (open)
      throw new Problem(
        409,
        'ALREADY_REQUESTED',
        'Already requested',
        'You already have an open request for this step.',
      );
    const id = uuidv7();
    const policy = await this.policies.forKind(body.kind);
    return this.submit(
      actor,
      ev.id,
      ev.caseId,
      'CreateApproval',
      'approval.request',
      id,
      {
        id,
        kind: body.kind,
        evidenceId: ev.id,
        ...(body.toOrg ? { toOrg: body.toOrg } : {}),
        reason: body.reason,
        // The ledger takes these as a stricter-than-floor policy; what it stores comes back in the receipt.
        required: policy.required,
        ttlHours: policy.ttlHours,
      },
      meta,
    );
  }

  async decide(actor: Actor, id: string, body: z.infer<typeof DecideApprovalRequest>, meta: Meta) {
    const a = await this.db.approval.findUnique({ where: { id } });
    if (!a) throw problems.notFound('Approval');
    const target = { resourceType: 'Approval', resourceId: a.id, caseId: a.caseId };
    await this.access.enforce(
      actor,
      'approval.decide',
      { requesterId: a.requesterId },
      target,
      meta,
    );
    if (a.requesterOrg !== actor.org) {
      await this.audit.record({
        ...actorFields(actor),
        action: 'approval.decide',
        ...target,
        result: 'DENY',
        reason: 'OTHER_ORG',
        ...meta,
      });
      throw problems.forbidden('OTHER_ORG');
    }
    if (a.status !== 'PENDING' || expired(a))
      throw new Problem(
        409,
        'NOT_DECIDABLE',
        'This request cannot be decided',
        expired(a) ? 'It has expired.' : `It is ${a.status.toLowerCase()}.`,
      );
    if (decisionsOf(a).some((d) => d.userId === actor.userId))
      throw new Problem(409, 'NOT_DECIDABLE', 'You have already decided this request');
    return this.submit(
      actor,
      a.evidenceId,
      a.caseId,
      'DecideApproval',
      'approval.decide',
      a.id,
      { approvalId: a.id, decision: body.decision, ...(body.note ? { note: body.note } : {}) },
      meta,
    );
  }

  async cancel(actor: Actor, id: string, meta: Meta) {
    const a = await this.db.approval.findUnique({ where: { id } });
    if (!a) throw problems.notFound('Approval');
    const target = { resourceType: 'Approval', resourceId: a.id, caseId: a.caseId };
    if (a.requesterId !== actor.userId) {
      await this.audit.record({
        ...actorFields(actor),
        action: 'approval.cancel',
        ...target,
        result: 'DENY',
        reason: 'NOT_REQUESTER',
        ...meta,
      });
      throw problems.forbidden('NOT_REQUESTER');
    }
    if (a.status !== 'PENDING' && a.status !== 'APPROVED')
      throw new Problem(409, 'NOT_DECIDABLE', `This request is ${a.status.toLowerCase()}`);
    return this.submit(
      actor,
      a.evidenceId,
      a.caseId,
      'CancelApproval',
      'approval.cancel',
      a.id,
      { approvalId: a.id },
      meta,
    );
  }

  private async submit(
    actor: Actor,
    evidenceId: string,
    caseId: string,
    fn: string,
    action: string,
    approvalId: string,
    payload: Record<string, unknown>,
    meta: Meta,
  ) {
    const outboxId = await this.db.$transaction(async (tx) => {
      const oid = await this.ledger.enqueue(tx, {
        org: actor.org,
        fn,
        evidenceId,
        createdById: actor.userId,
        payload: { actor: { userId: actor.userId, role: actor.roles[0] }, ...payload },
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action,
          resourceType: 'Approval',
          resourceId: approvalId,
          caseId,
          result: 'ALLOW',
          reason: fn,
          ...meta,
        },
        tx,
      );
      return oid;
    });
    const row = await this.ledger.settle(outboxId);
    if (row.state === 'FAILED')
      throw new Problem(
        409,
        'LEDGER_REFUSED',
        'The ledger refused this step',
        row.lastError ?? undefined,
      );
    const a = await this.db.approval.findUnique({ where: { id: approvalId } });
    return {
      outcome: row.state === 'DONE' ? ('COMMITTED' as const) : ('QUEUED' as const),
      approval: a ? ((await this.views(actor, [a]))[0] ?? null) : null,
    };
  }

  private async views(actor: Actor, rows: Approval[]) {
    if (!rows.length) return [];
    const userIds = new Set<string>();
    for (const a of rows) {
      userIds.add(a.requesterId);
      for (const d of decisionsOf(a)) userIds.add(d.userId);
    }
    const [users, evidence] = await Promise.all([
      this.db.user.findMany({ where: { id: { in: [...userIds] } }, include: { org: true } }),
      this.db.evidence.findMany({
        where: { id: { in: rows.map((a) => a.evidenceId) } },
        select: { id: true, code: true, title: true, case: { select: { code: true } } },
      }),
    ]);
    const people = new Map(users.map((u) => [u.id, personRef(u)]));
    const evs = new Map(evidence.map((e) => [e.id, e]));
    const supervisor = actor.roles.includes('SUPERVISOR');
    return rows.map((a) => {
      const e = evs.get(a.evidenceId);
      const ds = decisionsOf(a);
      const isExpired = expired(a);
      const pending = a.status === 'PENDING' && !isExpired;
      return {
        id: a.id,
        kind: a.kind,
        status: isExpired ? ('EXPIRED' as const) : a.status,
        evidence: { id: a.evidenceId, code: e?.code ?? '', title: e?.title ?? '' },
        caseCode: e?.case.code ?? '',
        requester: people.get(a.requesterId) ?? null,
        toOrg: a.toOrg,
        reason: a.reason,
        required: a.required,
        approvedCount: ds.filter((d) => d.decision === 'APPROVE').length,
        decisions: ds.map((d) => ({
          user: people.get(d.userId) ?? null,
          decision: d.decision,
          note: d.note ?? null,
          at: d.at,
        })),
        expiresAt: a.expiresAt.toISOString(),
        createdAt: a.createdAt.toISOString(),
        ledgerTxId: a.ledgerTxId,
        can: {
          decide:
            pending &&
            supervisor &&
            a.requesterOrg === actor.org &&
            a.requesterId !== actor.userId &&
            !ds.some((d) => d.userId === actor.userId),
          cancel:
            a.requesterId === actor.userId &&
            !isExpired &&
            (a.status === 'PENDING' || a.status === 'APPROVED'),
        },
      };
    });
  }
}
