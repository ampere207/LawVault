import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { Problem, problems } from '../../common/problem';
import type { InitiateTransferRequest } from '../../contracts';
import type { ApprovalKind, Evidence, OrgCode } from '../../generated/prisma/client';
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

const GATED = {
  setLegalHold: { action: 'legalHold.set', kind: 'LEGAL_HOLD_SET', fn: 'SetLegalHold' },
  releaseLegalHold: {
    action: 'legalHold.release',
    kind: 'LEGAL_HOLD_RELEASE',
    fn: 'ReleaseLegalHold',
  },
  dispose: { action: 'evidence.dispose', kind: 'DISPOSITION', fn: 'DisposeEvidence' },
} as const satisfies Record<string, { action: Action; kind: ApprovalKind; fn: string }>;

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
    const [events, queued, open] = await Promise.all([
      this.db.custodyEvent.findMany({ where: { evidenceId: ev.id }, orderBy: { seq: 'asc' } }),
      this.queued(ev.id),
      this.openApprovals(actor, ev.id),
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
    const ready = onLedger && !busy && holds;
    const live = ev.status !== 'DISPOSED';
    // Allowed now, or allowed once an approval is granted (the UI then offers "Request approval").
    const startable = (a: Action, extra: ResourceCtx = {}) => {
      const d = this.access.decide(actor, a, { ...ctx, ...extra });
      return d.allow || d.requires === 'APPROVAL';
    };
    const need = (a: Action, kind: ApprovalKind, extra: ResourceCtx = {}) => {
      const d = this.access.decide(actor, a, { ...ctx, ...extra });
      if (d.allow || d.requires !== 'APPROVAL') return 'NONE' as const;
      const mine = open.filter((x) => x.kind === kind);
      if (mine.some((x) => x.status === 'APPROVED')) return 'APPROVED' as const;
      return mine.length ? ('REQUESTED' as const) : ('REQUIRED' as const);
    };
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
      legalHold: ev.legalHold,
      can: {
        initiateTransfer:
          ready && ev.status === 'IN_CUSTODY' && startable('custody.initiateTransfer'),
        accept: onLedger && !busy && transferPending && decide('custody.accept'),
        reject: onLedger && !busy && transferPending && decide('custody.accept'),
        cancel: ready && transferPending && startable('custody.initiateTransfer'),
        setLegalHold: ready && !ev.legalHold && live && startable('legalHold.set'),
        releaseLegalHold: ready && ev.legalHold && startable('legalHold.release'),
        dispose:
          ready && !ev.legalHold && ev.status === 'IN_CUSTODY' && startable('evidence.dispose'),
      },
      approvals: {
        crossOrgTransfer: need('custody.initiateTransfer', 'TRANSFER', {
          toOrg: actor.org === 'POLICE' ? 'FSL' : 'POLICE',
        }),
        transfers: open
          .filter((a) => a.kind === 'TRANSFER' && a.toOrg)
          .map((a) => ({
            toOrg: a.toOrg as OrgCode,
            state: a.status === 'APPROVED' ? ('APPROVED' as const) : ('REQUESTED' as const),
          })),
        setLegalHold: need('legalHold.set', 'LEGAL_HOLD_SET'),
        releaseLegalHold: need('legalHold.release', 'LEGAL_HOLD_RELEASE'),
        dispose: need('evidence.dispose', 'DISPOSITION'),
      },
    };
  }

  /** The caller's own open (pending or approved, unexpired) requests for this item. */
  private openApprovals(actor: Actor, evidenceId: string) {
    return this.db.approval.findMany({
      where: {
        evidenceId,
        requesterId: actor.userId,
        status: { in: ['PENDING', 'APPROVED'] },
        expiresAt: { gt: new Date() },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  /** An approved request of the caller that covers this step, if the policy asks for one. */
  private async approvalFor(
    actor: Actor,
    evidenceId: string,
    kind: ApprovalKind,
    toOrg?: OrgCode,
  ): Promise<string | undefined> {
    const a = (await this.openApprovals(actor, evidenceId)).find(
      (x) => x.kind === kind && x.status === 'APPROVED' && (!toOrg || x.toOrg === toOrg),
    );
    return a?.id;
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
    const toOrg = body.toOrg as OrgCode;
    const approvalId = await this.approvalFor(actor, ev.id, 'TRANSFER', toOrg);
    const tctx: ResourceCtx = { ...ctx, toOrg, ...(approvalId ? { approvalGranted: true } : {}) };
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
        toOrg,
        ...(body.toUserId ? { toUserId: body.toUserId } : {}),
        reason: body.reason,
        ...(approvalId ? { approvalId } : {}),
      },
      meta,
    );
  }

  /**
   * Legal hold and disposition: the policy says whether an approval is needed; if so, the caller's approved request
   * is passed to the chaincode, which checks and consumes it in the same transaction (spec §11.4).
   */
  async gated(
    actor: Actor,
    id: string,
    step: 'setLegalHold' | 'releaseLegalHold' | 'dispose',
    reason: string,
    meta: Meta,
  ) {
    const { action, kind, fn } = GATED[step];
    const { ev, ctx, target } = await this.load(actor, id);
    const approvalId = await this.approvalFor(actor, ev.id, kind);
    const gctx: ResourceCtx = { ...ctx, ...(approvalId ? { approvalGranted: true } : {}) };
    await this.access.enforce(actor, action, gctx, target, meta);
    if (step === 'dispose' && ev.legalHold)
      throw new Problem(
        409,
        'LEGAL_HOLD',
        'Under legal hold',
        'An item under legal hold cannot be disposed. Release the hold first.',
      );
    return this.submit(
      actor,
      ev,
      gctx,
      action,
      fn,
      { reason, ...(approvalId ? { approvalId } : {}) },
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
    await this.access.enforce(actor, action, ctx, target, meta);
    return this.submit(
      actor,
      ev,
      ctx,
      action,
      fn,
      { transferSeq: seq, ...(reason ? { reason } : {}) },
      meta,
    );
  }
}
