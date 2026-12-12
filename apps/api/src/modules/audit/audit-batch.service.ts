import {
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
} from '@nestjs/common';
import type { AuditBatch } from '../../generated/prisma/client';
import { config } from '../../common/config';
import { problems } from '../../common/problem';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { OrgCode, Role } from '../../policy/policy';
import { buildTree } from '../anchoring/merkle';
import { LedgerService } from '../ledger/ledger.service';
import { LedgerPort, LedgerRuleError } from '../ledger/ports';
import { chainHash, GENESIS_HASH, hashedFields } from './audit.service';

const TICK_MS = 30_000;

/** Merkle root over audit events: the leaves are their eventHash values in seq order (RFC 6962 hashing). */
export function auditRoot(eventHashes: string[]): string {
  return buildTree(eventHashes).root;
}

/**
 * Audit batches (spec §11.6). Every AUDIT_BATCH_INTERVAL seconds, or as soon as AUDIT_BATCH_SIZE events are
 * waiting, the next run of events becomes a batch: its Merkle root is frozen in AuditBatch and RecordAuditBatch is
 * queued on Fabric (outbox). When the ledger accepts it the events are stamped with the batch id, and the root
 * later goes into public anchoring. A recorded root shows the log had these entries when it was recorded; it says
 * nothing about whether what they describe was right.
 */
@Injectable()
export class AuditBatchService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly log = new Logger(AuditBatchService.name);
  private timer: NodeJS.Timeout | null = null;
  private running: Promise<unknown> = Promise.resolve();

  constructor(
    private readonly db: PrismaService,
    private readonly ledger: LedgerService,
    private readonly port: LedgerPort,
  ) {}

  onApplicationBootstrap() {
    if (config().AUDIT_BATCH_INTERVAL <= 0) return;
    this.timer = setInterval(() => void this.cycle(false), TICK_MS);
    this.timer.unref();
  }

  async onModuleDestroy() {
    if (this.timer) clearInterval(this.timer);
    await this.running.catch(() => null);
  }

  /**
   * Settles batches waiting on the ledger, then cuts every batch that is due (all waiting events when `force`).
   * One run at a time. Returns the batches cut by this run.
   */
  cycle(force: boolean): Promise<AuditBatch[]> {
    const next = this.running.then(async () => {
      await this.settleAll();
      const cut: AuditBatch[] = [];
      for (;;) {
        const b = await this.build(force);
        if (!b) break;
        cut.push(b);
      }
      if (cut.length) {
        await this.ledger.drain();
        await this.settleAll();
      }
      return cut;
    });
    this.running = next.catch((e: unknown) => {
      this.log.error(`audit batch run failed: ${(e as Error).message}`);
    });
    return next;
  }

  private async settleAll() {
    const open = await this.db.auditBatch.findMany({
      where: { status: 'RECORDING', outboxId: { not: null } },
      orderBy: { number: 'asc' },
    });
    for (const b of open) if (b.outboxId) await this.ledger.settle(b.outboxId);
  }

  /** Cuts the next batch, or returns null when none is due. */
  private async build(force: boolean): Promise<AuditBatch | null> {
    const { AUDIT_BATCH_SIZE: size, AUDIT_BATCH_INTERVAL: interval } = config();
    return this.db.$transaction(async (tx) => {
      // The audit writer's lock: no event can be mid-insert, so nothing below the cut is still to come.
      await tx.$executeRaw`SELECT pg_advisory_xact_lock(7001)`;
      const last = await tx.auditBatch.findFirst({ orderBy: { number: 'desc' } });
      const events = await tx.auditEvent.findMany({
        where: { seq: { gt: last?.toSeq ?? 0n } },
        orderBy: { seq: 'asc' },
        take: size,
        select: { seq: true, eventHash: true, at: true },
      });
      const first = events[0];
      const end = events.at(-1);
      if (!first || !end) return null;
      const due =
        force ||
        events.length >= size ||
        (interval > 0 && Date.now() - first.at.getTime() >= interval * 1000);
      if (!due) return null;
      const id = uuidv7();
      const merkleRoot = auditRoot(events.map((e) => e.eventHash));
      const outboxId = await this.ledger.enqueue(tx, {
        org: 'POLICE',
        fn: 'RecordAuditBatch',
        payload: { id, fromSeq: Number(first.seq), toSeq: Number(end.seq), merkleRoot },
      });
      const b = await tx.auditBatch.create({
        data: {
          id,
          number: (last?.number ?? 0) + 1,
          fromSeq: first.seq,
          toSeq: end.seq,
          eventCount: events.length,
          merkleRoot,
          outboxId,
        },
      });
      this.log.log(
        `audit batch ${b.number}: events ${first.seq}..${end.seq} (${events.length}), root ${merkleRoot}`,
      );
      return b;
    });
  }

  view(b: AuditBatch) {
    return {
      id: b.id,
      number: b.number,
      fromSeq: b.fromSeq.toString(),
      toSeq: b.toSeq.toString(),
      eventCount: b.eventCount,
      merkleRoot: b.merkleRoot,
      status: b.status,
      ledgerTxId: b.ledgerTxId,
      lastError: b.lastError,
      createdAt: b.createdAt.toISOString(),
      recordedAt: b.recordedAt?.toISOString() ?? null,
    };
  }

  async list(limit: number) {
    const [items, waiting] = await Promise.all([
      this.db.auditBatch.findMany({ orderBy: { number: 'desc' }, take: limit }),
      this.waiting(),
    ]);
    return { items: items.map((b) => this.view(b)), unbatchedEvents: waiting };
  }

  private async waiting() {
    const last = await this.db.auditBatch.findFirst({ orderBy: { number: 'desc' } });
    return this.db.auditEvent.count({ where: { seq: { gt: last?.toSeq ?? 0n } } });
  }

  /**
   * Recomputes a batch from the events as they are now: the hash links inside its range (and into it), the
   * Merkle root, and the root on the ledger. Each part is reported separately; an unreachable ledger is
   * "unavailable", not a mismatch.
   */
  async verify(id: string) {
    const b = await this.db.auditBatch.findUnique({ where: { id } });
    if (!b) throw problems.notFound('Audit batch');
    const events = await this.db.auditEvent.findMany({
      where: { seq: { gte: b.fromSeq, lte: b.toSeq } },
      orderBy: { seq: 'asc' },
    });
    const before = await this.db.auditEvent.findFirst({
      where: { seq: { lt: b.fromSeq } },
      orderBy: { seq: 'desc' },
      select: { eventHash: true },
    });
    let prev = before?.eventHash ?? GENESIS_HASH;
    let firstBrokenSeq: string | null = null;
    for (const e of events) {
      const expected = chainHash(
        hashedFields({
          ...e,
          actorOrg: e.actorOrg as OrgCode | null,
          actorRoles: e.actorRoles as Role[],
        }),
        e.prevHash,
      );
      if (e.prevHash !== prev || e.eventHash !== expected) {
        firstBrokenSeq = e.seq.toString();
        break;
      }
      prev = e.eventHash;
    }
    const recomputedRoot = events.length ? auditRoot(events.map((e) => e.eventHash)) : null;
    const rootMatches = recomputedRoot === b.merkleRoot && events.length === b.eventCount;

    let ledger: {
      state: 'MATCHES' | 'DIFFERS' | 'NOT_RECORDED' | 'UNAVAILABLE';
      merkleRoot: string | null;
    };
    try {
      const rec = JSON.parse(await this.port.evaluate('POLICE', 'GetAuditBatch', b.id)) as {
        merkleRoot?: string;
        fromSeq?: number;
        toSeq?: number;
      };
      const same =
        rec.merkleRoot === b.merkleRoot &&
        rec.fromSeq === Number(b.fromSeq) &&
        rec.toSeq === Number(b.toSeq);
      ledger = { state: same ? 'MATCHES' : 'DIFFERS', merkleRoot: rec.merkleRoot ?? null };
    } catch (e) {
      ledger = {
        state:
          e instanceof LedgerRuleError && e.code === 'NOT_FOUND' ? 'NOT_RECORDED' : 'UNAVAILABLE',
        merkleRoot: null,
      };
    }
    return {
      batch: this.view(b),
      eventsFound: events.length,
      recomputedRoot,
      rootMatches,
      chain: { valid: firstBrokenSeq === null, firstBrokenSeq },
      ledger,
      valid: rootMatches && firstBrokenSeq === null && ledger.state === 'MATCHES',
    };
  }
}
