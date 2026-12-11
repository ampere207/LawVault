import {
  Inject,
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
} from '@nestjs/common';
import { createHash } from 'node:crypto';
import { createWriteStream } from 'node:fs';
import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { Readable } from 'node:stream';
import { pipeline } from 'node:stream/promises';
import { config } from '../../common/config';
import { Problem, problems } from '../../common/problem';
import type {
  IntegrityTrigger,
  RecoveryRequest,
  ResilienceScanKind,
  StorageObject,
  StorageState,
} from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AlertsService } from '../alerts/alerts.service';
import { AuditService } from '../audit/audit.service';
import { actorFields, type Meta } from '../cases/case-access.service';
import { personRef } from '../cases/cases.service';
import { LedgerService } from '../ledger/ledger.service';
import {
  BlobStore,
  ObjectMissing,
  PRIMARY_STORE,
  REPLICA_STORE,
  StoreUnavailable,
} from '../storage/ports';

type CopyState = StorageState;

async function sha256Of(source: AsyncIterable<Uint8Array>) {
  const h = createHash('sha256');
  for await (const chunk of source) h.update(chunk);
  return h.digest('hex');
}

const classify = (e: unknown): CopyState =>
  e instanceof ObjectMissing
    ? 'MISSING'
    : e instanceof StoreUnavailable
      ? 'UNAVAILABLE'
      : 'CORRUPT';

/**
 * Evidence availability and integrity monitor (spec §17). Availability scans probe every live copy (IPFS block
 * stat offline, S3 HEAD); integrity scans stream each copy and compare its ciphertext SHA-256 with the recorded
 * one. The four states stay distinct: an outage (UNAVAILABLE) is not data loss, a MISSING object is not tampering,
 * and a hash mismatch (CORRUPT) is escalated and never overwritten. Recovery copies a verified copy's ciphertext;
 * no content key is ever unwrapped here.
 */
@Injectable()
export class ResilienceService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly log = new Logger(ResilienceService.name);
  private timers: NodeJS.Timeout[] = [];
  private running: Promise<unknown> = Promise.resolve();

  constructor(
    private readonly db: PrismaService,
    private readonly ledger: LedgerService,
    private readonly audit: AuditService,
    private readonly alerts: AlertsService,
    @Inject(PRIMARY_STORE) private readonly primary: BlobStore,
    @Inject(REPLICA_STORE) private readonly replica: BlobStore,
  ) {}

  onApplicationBootstrap() {
    const c = config();
    if (c.RESILIENCE_AVAILABILITY_INTERVAL > 0)
      this.timers.push(
        setInterval(
          () => void this.scan('AVAILABILITY', 'SCHEDULED').catch(() => null),
          c.RESILIENCE_AVAILABILITY_INTERVAL * 1000,
        ),
      );
    if (c.RESILIENCE_INTEGRITY_INTERVAL > 0)
      this.timers.push(
        setInterval(
          () => void this.scan('INTEGRITY', 'SCHEDULED').catch(() => null),
          c.RESILIENCE_INTEGRITY_INTERVAL * 1000,
        ),
      );
    for (const t of this.timers) t.unref();
  }

  async onModuleDestroy() {
    for (const t of this.timers) clearInterval(t);
    await this.running.catch(() => null);
  }

  private store(backend: string): BlobStore {
    if (backend === this.primary.backend) return this.primary;
    if (backend === this.replica.backend) return this.replica;
    throw new Error(`unknown backend ${backend}`);
  }

  /** Scans run one at a time (a manual scan waits for a scheduled one). */
  private serial<T>(fn: () => Promise<T>): Promise<T> {
    const next = this.running.catch(() => null).then(fn);
    this.running = next.catch(() => null);
    return next;
  }

  scan(kind: ResilienceScanKind, trigger: IntegrityTrigger, actorUserId?: string) {
    return this.serial(() => this.runScan(kind, trigger, actorUserId));
  }

  private async probe(so: StorageObject, kind: ResilienceScanKind) {
    const store = this.store(so.backend);
    try {
      // The cheap probe first: it tells MISSING from UNAVAILABLE without a slow content fetch.
      await store.stat(so.locator);
      if (kind === 'AVAILABILITY')
        // Presence says nothing about the bytes: a copy found CORRUPT stays CORRUPT until recovered.
        return { state: so.state === 'CORRUPT' ? 'CORRUPT' : 'HEALTHY', sha: null } as const;
      const sha = await sha256Of(await store.get(so.locator));
      return { state: sha === so.ciphertextSha256 ? 'HEALTHY' : 'CORRUPT', sha } as const;
    } catch (e) {
      return { state: classify(e), sha: null } as const;
    }
  }

  private async runScan(kind: ResilienceScanKind, trigger: IntegrityTrigger, actorUserId?: string) {
    const startedAt = new Date();
    const copies = await this.db.storageObject.findMany({
      where: { quarantinedAt: null },
      orderBy: { createdAt: 'asc' },
    });
    const count = { HEALTHY: 0, UNAVAILABLE: 0, MISSING: 0, CORRUPT: 0 };
    let changed = 0;
    for (const so of copies) {
      const t0 = Date.now();
      const r = await this.probe(so, kind);
      count[r.state]++;
      const now = new Date();
      const moved = r.state !== so.state;
      if (moved) changed++;
      await this.db.storageObject.update({
        where: { id: so.id },
        data: {
          lastCheckedAt: now,
          ...(moved ? { state: r.state, stateSince: now } : {}),
          ...(kind === 'INTEGRITY' && r.state === 'HEALTHY' ? { lastVerifiedAt: now } : {}),
        },
      });
      // Every integrity pass and every state change is kept (append-only IntegrityCheck).
      if (kind === 'INTEGRITY' || moved)
        await this.db.integrityCheck.create({
          data: {
            id: uuidv7(),
            evidenceId: so.evidenceId,
            storageObjectId: so.id,
            trigger,
            result: r.state === 'HEALTHY' ? 'PASS' : r.state === 'CORRUPT' ? 'FAIL' : 'UNAVAILABLE',
            computedSha256: r.sha,
            scope: 'CIPHERTEXT',
            detail: r.state === 'HEALTHY' ? null : r.state,
            durationMs: Date.now() - t0,
            actorUserId: actorUserId ?? null,
          },
        });
      if (moved) await this.alert(so, r.state);
    }
    const finishedAt = new Date();
    return this.db.resilienceScan.create({
      data: {
        id: uuidv7(),
        kind,
        trigger,
        startedAt,
        finishedAt,
        objects: copies.length,
        healthy: count.HEALTHY,
        unavailable: count.UNAVAILABLE,
        missing: count.MISSING,
        corrupt: count.CORRUPT,
        changed,
        durationMs: finishedAt.getTime() - startedAt.getTime(),
      },
    });
  }

  /** Distinct, content-free alerts per condition (spec §11.7, §17): logged and raised in-app on each change. */
  private async alert(so: StorageObject, state: CopyState) {
    const what = `${so.backend} copy ${so.id} of evidence ${so.evidenceId}`;
    if (state === 'HEALTHY') {
      this.log.log(`STORAGE_RECOVERED ${what} is healthy again`);
      return;
    }
    const at = Date.now();
    const common = {
      evidenceId: so.evidenceId,
      details: { storageObjectId: so.id, backend: so.backend, state },
    };
    if (state === 'UNAVAILABLE') {
      this.log.warn(`STORAGE_UNAVAILABLE ${what}: backend did not answer (outage, not data loss)`);
      await this.alerts.raise({
        ...common,
        severity: 'WARN',
        kind: 'STORAGE_UNAVAILABLE',
        message: `The ${so.backend} copy did not answer (outage, not data loss)`,
        dedupeKey: `storage:UNAVAILABLE:${so.id}:${at}`,
      });
    } else if (state === 'MISSING') {
      this.log.warn(`OBJECT_MISSING ${what}: backend answered, object absent`);
      await this.alerts.raise({
        ...common,
        severity: 'HIGH',
        kind: 'OBJECT_MISSING',
        message: `The ${so.backend} copy is missing: the backend answered but the object is absent`,
        dedupeKey: `storage:MISSING:${so.id}:${at}`,
      });
    } else {
      this.log.error(`INTEGRITY_MISMATCH ${what}: ciphertext hash differs from the recorded one`);
      await this.alerts.raise({
        ...common,
        severity: 'CRITICAL',
        kind: 'INTEGRITY_MISMATCH',
        message: `The ${so.backend} copy failed its hash check: escalate, do not overwrite`,
        dedupeKey: `storage:CORRUPT:${so.id}:${at}`,
        notifyCaseLead: true,
      });
    }
  }

  // ------------------------------------------------------------------------------------------------- dashboard

  async dashboard() {
    const [live, lastA, lastI, recs] = await Promise.all([
      this.db.storageObject.findMany({
        where: { quarantinedAt: null },
        include: { evidence: { select: { code: true } } },
      }),
      this.db.resilienceScan.findFirst({
        where: { kind: 'AVAILABILITY' },
        orderBy: { finishedAt: 'desc' },
      }),
      this.db.resilienceScan.findFirst({
        where: { kind: 'INTEGRITY' },
        orderBy: { finishedAt: 'desc' },
      }),
      this.db.recoveryRequest.findMany({ orderBy: { requestedAt: 'desc' }, take: 50 }),
    ]);
    const grid = new Map<
      string,
      { healthy: number; unavailable: number; missing: number; corrupt: number }
    >();
    for (const so of live) {
      const g = grid.get(so.backend) ?? { healthy: 0, unavailable: 0, missing: 0, corrupt: 0 };
      g[so.state.toLowerCase() as keyof typeof g]++;
      grid.set(so.backend, g);
    }
    const healthyByEvidence = new Set(
      live.filter((s) => s.state === 'HEALTHY').map((s) => s.evidenceId),
    );
    const pending = new Map(
      recs.filter((r) => r.status === 'PENDING').map((r) => [r.storageObjectId, r.id]),
    );
    const problems = live
      .filter((s) => s.state !== 'HEALTHY')
      .sort((a, b) => (a.stateSince?.getTime() ?? 0) - (b.stateSince?.getTime() ?? 0))
      .map((s) => ({
        id: s.id,
        evidenceId: s.evidenceId,
        evidenceCode: s.evidence.code,
        backend: s.backend,
        isPrimary: s.isPrimary,
        state: s.state,
        stateSince: s.stateSince?.toISOString() ?? null,
        lastCheckedAt: s.lastCheckedAt?.toISOString() ?? null,
        lastVerifiedAt: s.lastVerifiedAt?.toISOString() ?? null,
        recoverable:
          (s.state === 'MISSING' || s.state === 'CORRUPT') && healthyByEvidence.has(s.evidenceId),
        pendingRecoveryId: pending.get(s.id) ?? null,
      }));
    const c = config();
    return {
      grid: [...grid.entries()].map(([backend, g]) => ({ backend: backend as 'IPFS', ...g })),
      lastAvailabilityScan: lastA ? this.scanView(lastA) : null,
      lastIntegrityScan: lastI ? this.scanView(lastI) : null,
      intervals: {
        availabilitySeconds: c.RESILIENCE_AVAILABILITY_INTERVAL,
        integritySeconds: c.RESILIENCE_INTEGRITY_INTERVAL,
      },
      problems,
      recoveries: await this.views(recs),
    };
  }

  scanView(s: {
    id: string;
    kind: ResilienceScanKind;
    trigger: IntegrityTrigger;
    startedAt: Date;
    finishedAt: Date;
    objects: number;
    healthy: number;
    unavailable: number;
    missing: number;
    corrupt: number;
    changed: number;
    durationMs: number;
  }) {
    return {
      ...s,
      startedAt: s.startedAt.toISOString(),
      finishedAt: s.finishedAt.toISOString(),
    };
  }

  private async views(rs: RecoveryRequest[]) {
    const ids = [
      ...new Set(rs.flatMap((r) => [r.requestedById, r.decidedById ?? r.requestedById])),
    ];
    const [users, evs] = await Promise.all([
      this.db.user.findMany({ where: { id: { in: ids } }, include: { org: true } }),
      this.db.evidence.findMany({
        where: { id: { in: [...new Set(rs.map((r) => r.evidenceId))] } },
        select: { id: true, code: true },
      }),
    ]);
    const u = new Map(users.map((x) => [x.id, personRef(x)]));
    const code = new Map(evs.map((e) => [e.id, e.code]));
    return rs.map((r) => ({
      id: r.id,
      evidenceId: r.evidenceId,
      evidenceCode: code.get(r.evidenceId) ?? '',
      storageObjectId: r.storageObjectId,
      backend: r.backend,
      condition: r.condition,
      reason: r.reason,
      status: r.status,
      requestedBy: u.get(r.requestedById) ?? null,
      requestedAt: r.requestedAt.toISOString(),
      decidedBy: r.decidedById ? (u.get(r.decidedById) ?? null) : null,
      decidedAt: r.decidedAt?.toISOString() ?? null,
      decisionNote: r.decisionNote,
      newStorageObjectId: r.newStorageObjectId,
      recoveredSha256: r.recoveredSha256,
      failureCode: r.failureCode,
      executedAt: r.executedAt?.toISOString() ?? null,
    }));
  }

  private async view(r: RecoveryRequest) {
    const [v] = await this.views([r]);
    if (!v) throw new Error('unreachable');
    return v;
  }

  // -------------------------------------------------------------------------------------------------- recovery

  async requestRecovery(
    actor: Actor,
    body: { storageObjectId: string; reason: string },
    meta: Meta,
  ) {
    const so = await this.db.storageObject.findUnique({ where: { id: body.storageObjectId } });
    if (!so || so.quarantinedAt) throw problems.notFound('Stored copy');
    if (so.state !== 'MISSING' && so.state !== 'CORRUPT')
      throw new Problem(
        409,
        'NOT_RECOVERABLE',
        'Nothing to recover',
        so.state === 'UNAVAILABLE'
          ? 'The backend is not answering. An outage is not data loss: wait for it to return, then scan again.'
          : 'This copy is healthy.',
      );
    const source = await this.healthySource(so);
    if (!source)
      throw new Problem(
        409,
        'NO_HEALTHY_COPY',
        'No healthy copy to recover from',
        'Every other copy of this item is also unavailable, missing or corrupt. Escalate: do not overwrite anything.',
      );
    const open = await this.db.recoveryRequest.findFirst({
      where: { storageObjectId: so.id, status: 'PENDING' },
    });
    if (open) return this.view(open);
    const r = await this.db.recoveryRequest.create({
      data: {
        id: uuidv7(),
        evidenceId: so.evidenceId,
        storageObjectId: so.id,
        backend: so.backend,
        condition: so.state,
        reason: body.reason,
        requestedById: actor.userId,
      },
    });
    await this.audit.record({
      ...actorFields(actor),
      action: 'resilience.requestRecovery',
      resourceType: 'RecoveryRequest',
      resourceId: r.id,
      result: 'ALLOW',
      ...meta,
    });
    return this.view(r);
  }

  private healthySource(target: StorageObject) {
    return this.db.storageObject.findFirst({
      where: {
        evidenceId: target.evidenceId,
        id: { not: target.id },
        state: 'HEALTHY',
        quarantinedAt: null,
      },
      orderBy: { isPrimary: 'desc' },
    });
  }

  private async loadPending(id: string) {
    const r = await this.db.recoveryRequest.findUnique({ where: { id } });
    if (!r) throw problems.notFound('Recovery request');
    if (r.status !== 'PENDING')
      throw new Problem(409, 'ALREADY_DECIDED', 'Already decided', `This request is ${r.status}.`);
    return r;
  }

  async reject(actor: Actor, id: string, note: string | undefined, meta: Meta) {
    const r = await this.loadPending(id);
    const out = await this.db.recoveryRequest.update({
      where: { id },
      data: {
        status: 'REJECTED',
        decidedById: actor.userId,
        decidedAt: new Date(),
        decisionNote: note ?? null,
      },
    });
    await this.audit.record({
      ...actorFields(actor),
      action: 'resilience.rejectRecovery',
      resourceType: 'RecoveryRequest',
      resourceId: r.id,
      result: 'ALLOW',
      ...meta,
    });
    return this.view(out);
  }

  /**
   * Approve and run: verify the source copy's ciphertext again, write it to the failed backend (IPFS: the same CID,
   * content-addressed; S3: a NEW object key, so the bad object is quarantined as found and never overwritten),
   * read the result back, then record RECOVERED_FROM_REPLICA on the ledger.
   */
  async approve(actor: Actor, id: string, note: string | undefined, meta: Meta) {
    const r = await this.loadPending(id);
    if (r.requestedById === actor.userId) {
      await this.audit.record({
        ...actorFields(actor),
        action: 'resilience.approveRecovery',
        resourceType: 'RecoveryRequest',
        resourceId: r.id,
        result: 'DENY',
        reason: 'SELF_APPROVAL',
        ...meta,
      });
      throw new Problem(
        403,
        'SELF_APPROVAL',
        'Not allowed',
        'A different supervisor must approve the recovery you requested.',
      );
    }
    return this.serial(() => this.execute(actor, r, note, meta));
  }

  private async execute(actor: Actor, r: RecoveryRequest, note: string | undefined, meta: Meta) {
    const decided = {
      decidedById: actor.userId,
      decidedAt: new Date(),
      decisionNote: note ?? null,
    };
    const finish = async (data: Partial<RecoveryRequest>) => {
      const out = await this.db.recoveryRequest.update({
        where: { id: r.id },
        data: { ...decided, executedAt: new Date(), ...data },
      });
      await this.audit.record({
        ...actorFields(actor),
        action: 'resilience.recover',
        resourceType: 'RecoveryRequest',
        resourceId: r.id,
        result: out.status === 'EXECUTED' ? 'ALLOW' : 'ERROR',
        reason: out.failureCode ?? undefined,
        ...meta,
      });
      return this.view(out);
    };
    const target = await this.db.storageObject.findUniqueOrThrow({
      where: { id: r.storageObjectId },
    });
    const source = await this.healthySource(target);
    if (!source) return finish({ status: 'FAILED', failureCode: 'NO_HEALTHY_COPY' });
    const dir = await mkdtemp(join(tmpdir(), 'lv-recover-'));
    try {
      const file = join(dir, 'copy.lvenc');
      const h = createHash('sha256');
      let size = 0;
      try {
        const src = await this.store(source.backend).get(source.locator);
        await pipeline(
          Readable.from(
            (async function* () {
              for await (const c of src) {
                h.update(c);
                size += c.length;
                yield c;
              }
            })(),
          ),
          createWriteStream(file, { mode: 0o600 }),
        );
      } catch (e) {
        return finish({ status: 'FAILED', failureCode: `SOURCE_${classify(e)}` });
      }
      // The source must hold exactly the bytes recorded for the target (same ciphertext on every backend).
      if (h.digest('hex') !== target.ciphertextSha256)
        return finish({ status: 'FAILED', failureCode: 'SOURCE_NOT_VERIFIED' });

      const store = this.store(target.backend);
      const newId = target.backend === 'IPFS' ? target.id : uuidv7();
      let locator: string;
      try {
        const ev = await this.db.evidence.findUniqueOrThrow({ where: { id: target.evidenceId } });
        locator = await store.put(
          file,
          size,
          target.backend === 'IPFS' ? '' : `sha256/${ev.sha256}/${newId}.lvenc`,
        );
      } catch (e) {
        return finish({ status: 'FAILED', failureCode: `WRITE_${classify(e)}` });
      }
      if (target.backend === 'IPFS' && locator !== target.locator)
        return finish({ status: 'FAILED', failureCode: 'CID_CHANGED' });
      let readBack: string;
      try {
        readBack = await sha256Of(await store.get(locator));
      } catch (e) {
        return finish({ status: 'FAILED', failureCode: `READBACK_${classify(e)}` });
      }
      if (readBack !== target.ciphertextSha256)
        return finish({ status: 'FAILED', failureCode: 'READBACK_MISMATCH' });

      const now = new Date();
      const outboxId = await this.db.$transaction(async (tx) => {
        if (target.backend === 'IPFS') {
          await tx.storageObject.update({
            where: { id: target.id },
            data: { state: 'HEALTHY', stateSince: now, lastCheckedAt: now, lastVerifiedAt: now },
          });
        } else {
          await tx.storageObject.create({
            data: {
              id: newId,
              evidenceId: target.evidenceId,
              backend: target.backend,
              locator,
              ciphertextSha256: target.ciphertextSha256,
              ciphertextSize: target.ciphertextSize,
              encFormat: target.encFormat,
              dekWrapped: target.dekWrapped,
              kekId: target.kekId,
              kekVersion: target.kekVersion,
              isPrimary: target.isPrimary,
              state: 'HEALTHY',
              stateSince: now,
              lastCheckedAt: now,
              lastVerifiedAt: now,
            },
          });
          await tx.storageObject.update({
            where: { id: target.id },
            data: { quarantinedAt: now, replacedById: newId },
          });
        }
        await tx.integrityCheck.create({
          data: {
            id: uuidv7(),
            evidenceId: target.evidenceId,
            storageObjectId: newId,
            trigger: 'RECOVERY',
            result: 'PASS',
            computedSha256: readBack,
            scope: 'CIPHERTEXT',
            detail: `RECOVERED_FROM_${source.backend}`,
            durationMs: 0,
            actorUserId: actor.userId,
          },
        });
        const ev = await tx.evidence.findUniqueOrThrow({ where: { id: target.evidenceId } });
        if (!ev.registeredTxId || !ev.currentHolderOrg) return null;
        return this.ledger.enqueue(tx, {
          org: ev.currentHolderOrg,
          fn: 'RecordRecovery',
          evidenceId: ev.id,
          createdById: actor.userId,
          payload: {
            actor: { userId: actor.userId, role: 'SUPERVISOR' },
            evidenceId: ev.id,
            reason: `${target.backend} copy ${target.state.toLowerCase()}; restored from the verified ${source.backend} copy (ciphertext SHA-256 read back)`,
            computedSha256: readBack,
          },
        });
      });
      if (outboxId) await this.ledger.settle(outboxId);
      this.log.log(`recovery ${r.id}: ${target.backend} copy restored from ${source.backend}`);
      return finish({
        status: 'EXECUTED',
        sourceObjectId: source.id,
        newStorageObjectId: newId,
        recoveredSha256: readBack,
        outboxId,
      });
    } finally {
      await rm(dir, { recursive: true, force: true });
    }
  }
}
