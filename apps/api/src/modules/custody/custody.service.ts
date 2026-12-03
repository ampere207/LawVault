import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { config } from '../../common/config';
import { Problem, problems } from '../../common/problem';
import type { InitiateTransferRequest } from '../../contracts';
import type { Evidence, OrgCode } from '../../generated/prisma/client';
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
import { EvidenceService } from '../evidence/evidence.service';
import { LedgerService } from '../ledger/ledger.service';

type Step = 'AcceptTransfer' | 'RejectTransfer' | 'CancelTransfer';

@Injectable()
export class CustodyService {
  constructor(
    private readonly db: PrismaService,
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
    private readonly ledger: LedgerService,
    private readonly evidence: EvidenceService,
  ) {}

  /** What custody asks of the caller now. Admins hold nothing (separation of duties). */
  async inbox(actor: Actor) {
    const include = { case: { select: { code: true } } } as const;
    const [incoming, holding] = await Promise.all([
      this.db.evidence.findMany({
        where: {
          pendingToOrg: actor.org,
          OR: [{ pendingToUserId: null }, { pendingToUserId: actor.userId }],
        },
        include,
        orderBy: { id: 'desc' },
        take: 100,
      }),
      this.db.evidence.findMany({
        where: { currentHolderUserId: actor.userId, registeredTxId: { not: null } },
        include,
        orderBy: { id: 'desc' },
        take: 100,
      }),
    ]);
    const summaries = await this.evidence.summaries([...incoming, ...holding]);
    const item = (e: (typeof incoming)[number]) => {
      const evidence = summaries.get(e.id);
      if (!evidence) throw new Error(`no summary for evidence ${e.id}`);
      return {
        evidence,
        caseCode: e.case.code,
        pending:
          e.pendingSeq && e.pendingKind
            ? {
                seq: e.pendingSeq,
                kind: e.pendingKind as 'TRANSFER' | 'COURT',
                fromOrg: e.currentHolderOrg,
              }
            : null,
      };
    };
    return { incoming: incoming.map(item), holding: holding.map(item) };
  }

  private async load(actor: Actor, id: string) {
    const ev = await this.db.evidence.findUnique({ where: { id } });
    if (!ev) throw problems.notFound('Evidence');
    const { ctx } = await this.access.load(actor, ev.caseId);
    const evCtx: ResourceCtx = {
      ...ctx,
      sharedWithActor: !!ctx.sharedWithActor || evidenceShared(actor, ev),
      isOwnCapture: ev.uploadedById === actor.userId,
      isRecipient: isRecipient(actor, ev),
      sensitivity: ev.sensitivity,
    };
    return {
      ev,
      ctx: evCtx,
      target: { resourceType: 'Evidence', resourceId: ev.id, caseId: ev.caseId },
    };
  }

  private async queued(evidenceId: string) {
    const lastDone = await this.db.ledgerOutbox.findFirst({
      where: { evidenceId, state: 'DONE' },
      orderBy: { createdAt: 'desc' },
      select: { createdAt: true },
    });
    return this.db.ledgerOutbox.findMany({
      where: {
        evidenceId,
        state: { in: ['PENDING', 'FAILED'] },
        ...(lastDone ? { createdAt: { gt: lastDone.createdAt } } : {}),
      },
      orderBy: { createdAt: 'asc' },
    });
  }

  private async timelineOf(actor: Actor, ev: Evidence, ctx: ResourceCtx) {
    const [events, queued] = await Promise.all([
      this.db.custodyEvent.findMany({ where: { evidenceId: ev.id }, orderBy: { seq: 'asc' } }),
      this.queued(ev.id),
    ]);
    const ids = new Set<string>();
    for (const e of events) {
      ids.add(e.actorUserId);
      if (e.toUserId) ids.add(e.toUserId);
    }
    if (ev.currentHolderUserId) ids.add(ev.currentHolderUserId);
    if (ev.pendingToUserId) ids.add(ev.pendingToUserId);
    const users = await this.db.user.findMany({
      where: { id: { in: [...ids] } },
      include: { org: true },
    });
    const people = new Map(users.map((u) => [u.id, personRef(u)]));
    const ref = (id: string | null) => (id ? (people.get(id) ?? null) : null);

    const onLedger = !!ev.registeredTxId;
    const busy = queued.some((q) => q.state === 'PENDING');
    const decide = (a: Action, extra: ResourceCtx = {}) =>
      this.access.decide(actor, a, { ...ctx, ...extra }).allow;
    const transferPending = ev.pendingKind === 'TRANSFER';
    const holds = ev.currentHolderOrg === actor.org;
    return {
      evidenceId: ev.id,
      status: ev.status,
      onLedger,
      holderOrg: ev.currentHolderOrg,
      holder: ref(ev.currentHolderUserId),
      pending:
        ev.pendingSeq && ev.pendingToOrg && ev.pendingKind
          ? {
              seq: ev.pendingSeq,
              kind: ev.pendingKind as 'TRANSFER' | 'COURT',
              toOrg: ev.pendingToOrg,
              toUser: ref(ev.pendingToUserId),
            }
          : null,
      events: events.map((e) => ({
        seq: e.seq,
        type: e.type,
        actorOrg: e.actorOrg,
        actor: ref(e.actorUserId),
        actorRole: e.actorRole,
        fromOrg: e.fromOrg,
        toOrg: e.toOrg,
        toUser: ref(e.toUserId),
        reason: e.reason,
        refSeq: e.refSeq,
        ledgerTxId: e.ledgerTxId,
        blockNumber: e.blockNumber?.toString() ?? null,
        occurredAt: e.occurredAt.toISOString(),
      })),
      queued: queued.map((q) => ({
        id: q.id,
        fn: q.fn,
        state: q.state as 'PENDING' | 'FAILED',
        attempts: q.attempts,
        lastError: q.lastError,
        createdAt: q.createdAt.toISOString(),
      })),
      can: {
        initiateTransfer:
          onLedger &&
          !busy &&
          holds &&
          ev.status === 'IN_CUSTODY' &&
          decide('custody.initiateTransfer', this.approvals()),
        accept: onLedger && !busy && transferPending && decide('custody.accept'),
        reject: onLedger && !busy && transferPending && decide('custody.accept'),
        cancel:
          onLedger &&
          !busy &&
          transferPending &&
          holds &&
          decide('custody.initiateTransfer', this.approvals()),
      },
    };
  }

  /** Phase 1 transfers are single-step (spec F2); approvals gate cross-org transfers from P3.1. */
  private approvals(): ResourceCtx {
    return config().CUSTODY_APPROVALS === 'true' ? {} : { approvalGranted: true };
  }

  async timeline(actor: Actor, id: string, meta: Meta) {
    const { ev, ctx, target } = await this.load(actor, id);
    await this.access.enforce(actor, 'evidence.viewMeta', ctx, target, meta);
    return this.timelineOf(actor, ev, ctx);
  }

  private async submit(
    actor: Actor,
    ev: Evidence,
    ctx: ResourceCtx,
    action: Action,
    fn: string,
    payload: Record<string, unknown>,
    meta: Meta,
  ) {
    if (!ev.registeredTxId)
      throw new Problem(
        409,
        'NOT_ON_LEDGER',
        'Not on the ledger yet',
        'Custody steps start once the item is registered.',
      );
    if ((await this.queued(ev.id)).some((q) => q.state === 'PENDING'))
      throw new Problem(
        409,
        'LEDGER_BUSY',
        'A ledger step is still pending',
        'Wait for the previous step to commit.',
      );
    const outboxId = await this.db.$transaction(async (tx) => {
      const id = await this.ledger.enqueue(tx, {
        org: actor.org,
        fn,
        evidenceId: ev.id,
        createdById: actor.userId,
        payload: {
          actor: { userId: actor.userId, role: actor.roles[0] },
          evidenceId: ev.id,
          ...payload,
        },
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action,
          resourceType: 'Evidence',
          resourceId: ev.id,
          caseId: ev.caseId,
          result: 'ALLOW',
          reason: fn,
          ...meta,
        },
        tx,
      );
      return id;
    });
    const row = await this.ledger.settle(outboxId);
    if (row.state === 'FAILED')
      throw new Problem(
        409,
        'LEDGER_REFUSED',
        'The ledger refused this step',
        row.lastError ?? undefined,
      );
    const fresh = await this.db.evidence.findUniqueOrThrow({ where: { id: ev.id } });
    return {
      outcome: row.state === 'DONE' ? ('COMMITTED' as const) : ('QUEUED' as const),
      timeline: await this.timelineOf(actor, fresh, ctx),
    };
  }

  async initiate(
    actor: Actor,
    id: string,
    body: z.infer<typeof InitiateTransferRequest>,
    meta: Meta,
  ) {
    const { ev, ctx, target } = await this.load(actor, id);
    const tctx = { ...ctx, toOrg: body.toOrg, ...this.approvals() };
    await this.access.enforce(actor, 'custody.initiateTransfer', tctx, target, meta);
    if (body.toUserId) {
      const u = await this.db.user.findUnique({
        where: { id: body.toUserId },
        include: { org: true },
      });
      const usable =
        u &&
        u.status === 'ACTIVE' &&
        u.org.code === body.toOrg &&
        u.roles.some((r) => r !== 'SYSTEM_ADMIN');
      if (!usable)
        throw new Problem(
          422,
          'UNKNOWN_RECIPIENT',
          'Recipient not found',
          'No active user of that organisation matches.',
        );
    }
    return this.submit(
      actor,
      ev,
      tctx,
      'custody.initiateTransfer',
      'InitiateTransfer',
      {
        toOrg: body.toOrg as OrgCode,
        ...(body.toUserId ? { toUserId: body.toUserId } : {}),
        reason: body.reason,
      },
      meta,
    );
  }

  async respond(
    actor: Actor,
    id: string,
    seq: number,
    fn: Step,
    reason: string | undefined,
    meta: Meta,
  ) {
    const { ev, ctx, target } = await this.load(actor, id);
    const action: Action = fn === 'CancelTransfer' ? 'custody.initiateTransfer' : 'custody.accept';
    const actx = fn === 'CancelTransfer' ? { ...ctx, ...this.approvals() } : ctx;
    await this.access.enforce(actor, action, actx, target, meta);
    return this.submit(
      actor,
      ev,
      actx,
      action,
      fn,
      { transferSeq: seq, ...(reason ? { reason } : {}) },
      meta,
    );
  }
}
