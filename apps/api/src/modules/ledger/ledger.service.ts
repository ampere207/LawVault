import {
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
} from '@nestjs/common';
import type { LedgerOutbox, OrgCode, Prisma } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { LedgerApproval, LedgerReceipt } from './mock-ledger';
import { LedgerPort, LedgerRuleError, type Submitted } from './ports';

const TICK_MS = 2_000;
const MAX_BACKOFF_MS = 5 * 60_000;

export interface Enqueue {
  org: OrgCode;
  fn: string;
  evidenceId?: string;
  payload: Record<string, unknown>;
  createdById?: string;
}

/**
 * Ledger outbox (spec §9.7). Business code writes an outbox row in its own transaction; this worker submits rows in
 * creation order (so custody steps of one item never overtake each other), mirrors the committed receipt into
 * Postgres (CustodyEvent + Evidence custody fields) and never marks anything as on-ledger before the commit.
 * Rule rejections fail the row; an unreachable ledger keeps it pending with backoff.
 */
@Injectable()
export class LedgerService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly log = new Logger(LedgerService.name);
  private timer: NodeJS.Timeout | undefined;
  private running: Promise<void> | null = null;
  private again = false;

  constructor(
    private readonly db: PrismaService,
    private readonly ledger: LedgerPort,
  ) {}

  onApplicationBootstrap() {
    this.timer = setInterval(() => void this.drain(), TICK_MS);
    this.timer.unref();
    void this.drain();
  }

  async onModuleDestroy() {
    clearInterval(this.timer);
    await this.running;
    await this.ledger.close();
  }

  /** Adds a submission to the outbox inside the caller's transaction; the row id is the idempotency key. */
  async enqueue(tx: Prisma.TransactionClient, o: Enqueue): Promise<string> {
    const id = uuidv7();
    await tx.ledgerOutbox.create({
      data: {
        id,
        org: o.org,
        fn: o.fn,
        evidenceId: o.evidenceId ?? null,
        payload: { ...o.payload, idempotencyKey: id } as Prisma.InputJsonValue,
        createdById: o.createdById ?? null,
      },
    });
    return id;
  }

  /** Processes every due row; concurrent callers share one run. */
  drain(): Promise<void> {
    if (this.running) {
      this.again = true;
      return this.running;
    }
    this.running = (async () => {
      do {
        this.again = false;
        await this.loop();
      } while (this.again);
    })()
      .catch((e: unknown) => this.log.error(`outbox run failed: ${(e as Error).message}`))
      .finally(() => {
        this.running = null;
      });
    return this.running;
  }

  /** Drains and returns the row's state afterwards (QUEUED when the ledger is unreachable). */
  async settle(id: string): Promise<LedgerOutbox> {
    await this.drain();
    const row = await this.db.ledgerOutbox.findUniqueOrThrow({ where: { id } });
    if (row.state === 'PENDING' && row.attempts === 0) {
      // Another run held the queue when this row was added; run once more.
      await this.drain();
      return this.db.ledgerOutbox.findUniqueOrThrow({ where: { id } });
    }
    return row;
  }

  private async loop() {
    for (;;) {
      const row = await this.db.ledgerOutbox.findFirst({
        where: { state: 'PENDING', nextAttemptAt: { lte: new Date() } },
        orderBy: { createdAt: 'asc' },
      });
      if (!row) return;
      // Stop at the first unreachable submission: later rows may depend on it.
      if (!(await this.process(row))) return;
    }
  }

  private async process(row: LedgerOutbox): Promise<boolean> {
    let out: Submitted;
    try {
      out = await this.ledger.submit(row.org, row.fn, JSON.stringify(row.payload));
    } catch (e) {
      if (e instanceof LedgerRuleError) {
        await this.db.ledgerOutbox.update({
          where: { id: row.id },
          data: {
            state: 'FAILED',
            lastError: `${e.code}: ${e.message}`,
            attempts: { increment: 1 },
          },
        });
        this.log.warn(`ledger refused ${row.fn} (${row.id}): ${e.code}`);
        if (row.fn === 'RegisterDossier')
          await this.db.dossier.updateMany({
            where: { outboxId: row.id, status: 'REGISTERING' },
            data: { status: 'FAILED' },
          });
        if (row.fn === 'RecordAuditBatch')
          await this.db.auditBatch.updateMany({
            where: { outboxId: row.id, status: 'RECORDING' },
            data: { status: 'FAILED', lastError: `${e.code}: ${e.message}`.slice(0, 300) },
          });
        return true;
      }
      const attempts = row.attempts + 1;
      const backoff = Math.min(MAX_BACKOFF_MS, 1000 * 2 ** attempts) * (0.75 + Math.random() / 2);
      await this.db.ledgerOutbox.update({
        where: { id: row.id },
        data: {
          attempts,
          lastError: (e as Error).message.slice(0, 500),
          nextAttemptAt: new Date(Date.now() + backoff),
        },
      });
      if (attempts === 1 || attempts % 10 === 0)
        this.log.warn(
          `ledger unavailable for ${row.fn} (attempt ${attempts}): ${(e as Error).message}`,
        );
      return false;
    }
    await this.applyReceipt(row, out);
    return true;
  }

  private async applyReceipt(row: LedgerOutbox, out: Submitted) {
    const r = JSON.parse(out.payload) as Partial<LedgerReceipt>;
    await this.db.$transaction(async (tx) => {
      await tx.ledgerOutbox.update({
        where: { id: row.id },
        data: {
          state: 'DONE',
          txId: r.event?.txId ?? out.txId,
          blockNumber: out.blockNumber,
          doneAt: new Date(),
          attempts: { increment: 1 },
          lastError: null,
        },
      });
      if (row.fn === 'RegisterDevice') {
        const id = String((row.payload as { id?: unknown }).id);
        await tx.device.updateMany({
          where: { id, status: 'PENDING_LEDGER' },
          data: { status: 'ACTIVE', registeredTxId: out.txId },
        });
      }
      if (row.fn === 'RegisterDossier') {
        const d = r as unknown as { txId?: string; registeredAt?: string };
        await tx.dossier.updateMany({
          where: { outboxId: row.id, status: 'REGISTERING' },
          data: {
            status: 'REGISTERED',
            registeredTxId: d.txId ?? out.txId,
            registeredAt: d.registeredAt ? new Date(d.registeredAt) : new Date(),
          },
        });
      }
      if (row.fn === 'RecordAnchor') {
        const d = r as unknown as { txId?: string; recordedAt?: string };
        await tx.anchor.updateMany({
          where: { outboxId: row.id, status: 'RECORDING' },
          data: {
            status: 'RECORDED',
            ledgerTxId: d.txId ?? out.txId,
            recordedAt: d.recordedAt ? new Date(d.recordedAt) : new Date(),
          },
        });
      }
      if (row.fn === 'RecordAuditBatch') {
        const d = r as unknown as { txId?: string; at?: string };
        const b = await tx.auditBatch.findFirst({
          where: { outboxId: row.id, status: 'RECORDING' },
        });
        if (b) {
          await tx.auditBatch.update({
            where: { id: b.id },
            data: {
              status: 'RECORDED',
              ledgerTxId: d.txId ?? out.txId,
              recordedAt: d.at ? new Date(d.at) : new Date(),
              lastError: null,
            },
          });
          // The one change the audit table allows: attaching the batch, once (migration identity_rbac).
          await tx.auditEvent.updateMany({
            where: { seq: { gte: b.fromSeq, lte: b.toSeq }, batchId: null },
            data: { batchId: b.id },
          });
        }
      }
      if (r.approval) await this.mirrorApproval(tx, r.approval);
      if (!r.event || !r.evidence) return;
      const ev = r.event;
      const e = r.evidence;
      // A replayed idempotency key returns the original receipt from an earlier block.
      const sameTx = ev.txId === out.txId;
      await tx.custodyEvent.createMany({
        skipDuplicates: true,
        data: [
          {
            id: uuidv7(),
            evidenceId: ev.evidenceId,
            seq: ev.seq,
            type: ev.type,
            actorOrg: ev.actorOrg,
            actorUserId: ev.actorUserId,
            actorRole: ev.actorRole,
            fromOrg: ev.fromOrg ?? null,
            toOrg: ev.toOrg ?? null,
            toUserId: ev.toUserId ?? null,
            reason: ev.reason ?? null,
            refSeq: ev.refSeq ?? null,
            details:
              ev.result || ev.computedSha256 || ev.approvalId
                ? {
                    result: ev.result ?? null,
                    computedSha256: ev.computedSha256 ?? null,
                    approvalId: ev.approvalId ?? null,
                  }
                : undefined,
            ledgerTxId: ev.txId,
            blockNumber: sameTx ? out.blockNumber : null,
            occurredAt: new Date(ev.at),
          },
        ],
      });
      const current = await tx.evidence.findUnique({
        where: { id: e.id },
        select: { custodySeq: true },
      });
      // Only move forward: an older receipt (retry) must not roll custody back.
      if (!current || current.custodySeq > e.seq) return;
      await tx.evidence.update({
        where: { id: e.id },
        data: {
          status: e.status as 'IN_CUSTODY',
          currentHolderOrg: e.holderOrg,
          currentHolderUserId: e.holderUserId ?? null,
          legalHold: e.legalHold,
          custodySeq: e.seq,
          pendingSeq: e.pending?.seq ?? null,
          pendingToOrg: e.pending?.toOrg ?? null,
          pendingToUserId: e.pending?.toUserId ?? null,
          pendingKind: e.pending?.kind ?? null,
          ...(ev.type === 'REGISTERED' || ev.type === 'DERIVATIVE_REGISTERED'
            ? { registeredTxId: ev.txId, registeredAt: new Date(ev.at) }
            : {}),
        },
      });
      // Crypto-shredding (spec P3.1): once DISPOSED is on the ledger, destroy every wrapped content key. The
      // ciphertext stays but can no longer be opened. Copies already downloaded cannot be recalled.
      if (ev.type === 'DISPOSED') {
        await tx.storageObject.updateMany({
          where: { evidenceId: e.id },
          data: { dekWrapped: SHREDDED },
        });
        await tx.evidence.update({ where: { id: e.id }, data: { shreddedAt: new Date() } });
        this.log.log(`content keys destroyed for disposed evidence ${e.id}`);
      }
    });
  }

  private async mirrorApproval(tx: Prisma.TransactionClient, a: LedgerApproval) {
    const ev = await tx.evidence.findUnique({
      where: { id: a.evidenceId },
      select: { caseId: true },
    });
    if (!ev) return;
    const data = {
      kind: a.kind,
      status: a.status,
      evidenceId: a.evidenceId,
      caseId: ev.caseId,
      requesterId: a.requesterId,
      requesterOrg: a.requesterOrg,
      toOrg: a.toOrg ?? null,
      reason: a.reason,
      required: a.required,
      decisions: a.decisions,
      expiresAt: new Date(a.expiresAt),
      executedSeq: a.executedSeq ?? null,
      ledgerTxId: a.txId,
      createdAt: new Date(a.createdAt),
    };
    const current = await tx.approval.findUnique({
      where: { id: a.id },
      select: { decisions: true, status: true },
    });
    // A replayed (older) receipt must not roll an approval back.
    if (current) {
      const older =
        (current.decisions as unknown[]).length > a.decisions.length ||
        (['EXECUTED', 'CANCELLED', 'REJECTED'].includes(current.status) &&
          current.status !== a.status);
      if (older) return;
      await tx.approval.update({ where: { id: a.id }, data });
    } else await tx.approval.create({ data: { id: a.id, ...data } });
  }
}

/** Marker left in place of a destroyed wrapped DEK. */
export const SHREDDED = 'SHREDDED';
