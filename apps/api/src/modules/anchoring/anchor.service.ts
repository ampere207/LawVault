import {
  Inject,
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
} from '@nestjs/common';
import type { Anchor, Prisma } from '../../generated/prisma/client';
import { config } from '../../common/config';
import { problems } from '../../common/problem';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, type Meta } from '../cases/case-access.service';
import { LedgerService } from '../ledger/ledger.service';
import { anchorLeaf, buildTree, type AnchorLeafFields, type MerkleStep } from './merkle';
import { otsFile, upgradeReceipt } from './ots';
import {
  ANCHOR_FALLBACK,
  AnchorPort,
  PermanentAnchorError,
  type AnchorBatch,
  type Submitted,
} from './ports';

/** Most events in one batch; the rest go in the next one. */
const MAX_BATCH = 5_000;
const POLL_MS = 20_000;
/** How often an OpenTimestamps receipt is taken back to its calendars (Bitcoin confirms in hours). */
const OTS_CHECK_MS = 60 * 60_000;
/** Primary failures before switching a pending batch to the fallback network. */
const FALLBACK_AFTER = 3;
const REGISTERING = new Set(['REGISTERED', 'DERIVATIVE_REGISTERED']);

interface Candidate {
  kind: 'CUSTODY' | 'DOSSIER' | 'AUDIT_BATCH';
  refId: string;
  evidenceId: string;
  fields: AnchorLeafFields;
}

/**
 * Public anchoring (spec §9.8). Every ANCHOR_INTERVAL seconds (or "Anchor now"), the ledger events not yet in any
 * batch become leaves of an RFC 6962 Merkle tree; the root goes to LawVaultAnchor on Polygon Amoy (fallback
 * OpenTimestamps), and after N confirmations the anchor is recorded on Fabric with RecordAnchor (outbox). Each
 * step is idempotent and resumes after a restart. A root shows the events existed when it was anchored, nothing
 * about whether evidence content is true.
 */
@Injectable()
export class AnchorService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly log = new Logger(AnchorService.name);
  private timers: NodeJS.Timeout[] = [];
  private running: Promise<Anchor | null> | null = null;

  constructor(
    private readonly db: PrismaService,
    private readonly ledger: LedgerService,
    private readonly audit: AuditService,
    private readonly port: AnchorPort,
    @Inject(ANCHOR_FALLBACK) private readonly fallback: AnchorPort | null,
  ) {}

  onApplicationBootstrap() {
    const every = config().ANCHOR_INTERVAL;
    if (every > 0) this.timers.push(setInterval(() => void this.cycle(true), every * 1000));
    this.timers.push(setInterval(() => void this.cycle(false), POLL_MS));
    this.timers.push(setInterval(() => void this.upgradeOtsReceipts(), OTS_CHECK_MS));
    for (const t of this.timers) t.unref();
    // Also once shortly after start: an API restarted more often than hourly would otherwise never check.
    setTimeout(() => void this.upgradeOtsReceipts(), 60_000).unref();
  }

  /** Test seam for the calendar requests. */
  otsFetch: typeof fetch = fetch;

  /**
   * `ots upgrade` for OpenTimestamps batches still without a Bitcoin attestation: asks the calendars again
   * (at most once per OTS_CHECK_MS per batch) and stores the merged receipt. Returns the batches that changed.
   */
  async upgradeOtsReceipts(now = new Date()): Promise<number[]> {
    const due = await this.db.anchor.findMany({
      where: {
        network: 'OTS',
        otsReceipt: { not: null },
        otsBitcoinHeight: null,
        OR: [
          { otsCheckedAt: null },
          { otsCheckedAt: { lt: new Date(now.getTime() - OTS_CHECK_MS) } },
        ],
      },
      orderBy: { batchId: 'asc' },
      take: 20,
    });
    const changed: number[] = [];
    for (const a of due) {
      if (!a.otsReceipt) continue;
      try {
        const r = await upgradeReceipt(
          Buffer.from(a.merkleRoot, 'hex'),
          Buffer.from(a.otsReceipt),
          this.otsFetch,
        );
        await this.db.anchor.update({
          where: { id: a.id },
          data: {
            otsCheckedAt: now,
            ...(r.changed
              ? {
                  otsReceipt: new Uint8Array(r.receipt),
                  otsBitcoinHeight: r.bitcoinHeights[0] ?? null,
                }
              : {}),
          },
        });
        for (const f of r.failed)
          this.log.warn(`anchor batch ${a.batchId}: OTS calendar ${f.uri} not asked: ${f.reason}`);
        if (r.changed) {
          changed.push(a.batchId);
          this.log.log(
            `anchor batch ${a.batchId}: OpenTimestamps receipt upgraded` +
              (r.bitcoinHeights.length ? ` (Bitcoin block ${r.bitcoinHeights[0]})` : ''),
          );
        }
      } catch (e) {
        // A receipt we cannot parse is left exactly as stored; the batch keeps its calendar commitment.
        this.log.warn(`anchor batch ${a.batchId}: OTS upgrade failed: ${(e as Error).message}`);
        await this.db.anchor.update({ where: { id: a.id }, data: { otsCheckedAt: now } });
      }
    }
    return changed;
  }

  /** The batch's receipt as a detached `.ots` file (`ots verify -d <merkleRoot> batch.ots`). */
  async otsFileFor(batchId: number): Promise<Buffer> {
    const a = await this.db.anchor.findUnique({ where: { batchId } });
    if (!a?.otsReceipt) throw problems.notFound('OpenTimestamps receipt');
    return otsFile(Buffer.from(a.merkleRoot, 'hex'), Buffer.from(a.otsReceipt));
  }

  async onModuleDestroy() {
    for (const t of this.timers) clearInterval(t);
    await this.running;
  }

  /** "Anchor now" (spec §9.8 admin button). */
  async runNow(actor: Actor, meta: Meta) {
    const anchor = await this.cycle(true);
    await this.audit.record({
      ...actorFields(actor),
      action: 'anchor.run',
      resourceType: 'Anchor',
      resourceId: anchor?.id ?? null,
      result: 'ALLOW',
      ...meta,
    });
    return { anchor: anchor ? this.view(anchor) : null };
  }

  async list(limit: number) {
    const [items, unanchored] = await Promise.all([
      this.db.anchor.findMany({ orderBy: { batchId: 'desc' }, take: limit }),
      this.countUnanchored(),
    ]);
    const kinds = await this.db.anchorLeaf.groupBy({
      by: ['anchorId', 'kind'],
      where: { anchorId: { in: items.map((a) => a.id) } },
      _count: { _all: true },
    });
    const leafKinds = (id: string) => {
      const n = (k: string) =>
        kinds.find((x) => x.anchorId === id && x.kind === k)?._count._all ?? 0;
      return { custody: n('CUSTODY'), dossier: n('DOSSIER'), auditBatch: n('AUDIT_BATCH') };
    };
    return {
      items: items.map((a) => this.view(a, leafKinds(a.id))),
      mode: config().ANCHOR_MODE,
      intervalSeconds: config().ANCHOR_INTERVAL,
      unanchoredEvents: unanchored,
    };
  }

  /** Public inclusion proof of one leaf. */
  async proof(batchId: number, leaf: string) {
    const a = await this.db.anchor.findUnique({ where: { batchId } });
    const l = a
      ? await this.db.anchorLeaf.findUnique({ where: { anchorId_leaf: { anchorId: a.id, leaf } } })
      : null;
    if (!a || !l) throw problems.notFound('Anchor proof');
    return this.publicProof(a, l);
  }

  /** The anchor proof of an item's registration event, for the public verify answer; null if not batched yet. */
  async proofForEvidence(evidenceId: string) {
    const leaves = await this.db.anchorLeaf.findMany({
      where: { evidenceId, kind: 'CUSTODY' },
      include: { anchor: true },
    });
    const l = leaves.find((x) =>
      REGISTERING.has((x.fields as { eventType?: string }).eventType ?? ''),
    );
    return l ? this.publicProof(l.anchor, l) : null;
  }

  async proofForDossier(dossierId: string) {
    const l = await this.db.anchorLeaf.findUnique({
      where: { refId: dossierId },
      include: { anchor: true },
    });
    return l ? this.publicProof(l.anchor, l) : null;
  }

  /** Anchor summaries for evidence items (dossier manifest and PDF); only batches published somewhere. */
  async summaries(evidenceIds: string[]) {
    const leaves = await this.db.anchorLeaf.findMany({
      where: { evidenceId: { in: evidenceIds }, kind: 'CUSTODY' },
      include: { anchor: true },
    });
    const out = new Map<string, Anchor>();
    for (const l of leaves) {
      if (!REGISTERING.has((l.fields as { eventType?: string }).eventType ?? '')) continue;
      if (!['CONFIRMED', 'RECORDING', 'RECORDED'].includes(l.anchor.status)) continue;
      if (l.anchor.network === 'NOOP') continue;
      out.set(l.evidenceId, l.anchor);
    }
    return out;
  }

  explorerUrl(a: Pick<Anchor, 'network' | 'txHash'>) {
    return a.network === 'POLYGON_AMOY' && a.txHash
      ? `${config().AMOY_EXPLORER_URL.replace(/\/$/, '')}/tx/${a.txHash}`
      : null;
  }

  view(
    a: Anchor,
    leafKinds: { custody: number; dossier: number; auditBatch: number } | null = null,
  ) {
    return {
      id: a.id,
      batchId: a.batchId,
      merkleRoot: a.merkleRoot,
      eventCount: a.eventCount,
      fromBlock: Number(a.fromBlock),
      toBlock: Number(a.toBlock),
      network: a.network,
      status: a.status,
      txHash: a.txHash,
      chainId: a.chainId,
      contract: a.contract,
      chainBlockNumber: a.chainBlockNumber === null ? null : Number(a.chainBlockNumber),
      explorerUrl: this.explorerUrl(a),
      ots: a.otsReceipt
        ? {
            bitcoinHeight: a.otsBitcoinHeight,
            checkedAt: a.otsCheckedAt?.toISOString() ?? null,
          }
        : null,
      leafKinds,
      attempts: a.attempts,
      lastError: a.lastError,
      ledgerTxId: a.ledgerTxId,
      createdAt: a.createdAt.toISOString(),
      submittedAt: a.submittedAt?.toISOString() ?? null,
      confirmedAt: a.confirmedAt?.toISOString() ?? null,
      recordedAt: a.recordedAt?.toISOString() ?? null,
    };
  }

  private publicProof(
    a: Anchor,
    l: { fields: Prisma.JsonValue; leaf: string; proof: Prisma.JsonValue },
  ) {
    return {
      batchId: a.batchId,
      network: a.network,
      status: a.status,
      merkleRoot: a.merkleRoot,
      txHash: a.txHash,
      chainId: a.chainId,
      contract: a.contract,
      explorerUrl: this.explorerUrl(a),
      anchoredAt: a.confirmedAt?.toISOString() ?? null,
      fields: l.fields as unknown as AnchorLeafFields,
      leaf: l.leaf,
      proof: l.proof as unknown as MerkleStep[],
    };
  }

  /** One run at a time; a caller arriving during a run waits for it, then runs its own if it wants a new batch. */
  cycle(build: boolean): Promise<Anchor | null> {
    const prev = this.running;
    const next = (async () => {
      await prev?.catch(() => null);
      await this.advanceAll();
      if (!build) return null;
      if (await this.db.anchor.count({ where: { status: 'PENDING' } })) return null;
      const a = await this.build();
      return a ? this.advance(a) : null;
    })();
    this.running = next.catch((e: unknown) => {
      this.log.error(`anchor run failed: ${(e as Error).message}`);
      return null;
    });
    return next;
  }

  private async advanceAll() {
    const open = await this.db.anchor.findMany({
      where: { status: { in: ['PENDING', 'SUBMITTED', 'CONFIRMED', 'RECORDING'] } },
      orderBy: { batchId: 'asc' },
    });
    for (const a of open) await this.advance(a);
  }

  private async candidates(): Promise<Candidate[]> {
    const custody = await this.db.$queryRaw<
      Array<{
        id: string;
        evidenceId: string;
        seq: number;
        type: string;
        ledgerTxId: string;
        blockNumber: bigint | null;
        sha256: string;
      }>
    >`SELECT c.id, c."evidenceId", c.seq, c.type, c."ledgerTxId", c."blockNumber", e.sha256
      FROM "CustodyEvent" c JOIN "Evidence" e ON e.id = c."evidenceId"
      WHERE c."ledgerTxId" <> '' AND NOT EXISTS (SELECT 1 FROM "AnchorLeaf" l WHERE l."refId" = c.id)
      ORDER BY c."occurredAt", c.id
      LIMIT ${MAX_BATCH}`;
    const dossiers = await this.db.$queryRaw<
      Array<{
        id: string;
        manifestSha256: string;
        registeredTxId: string;
        blockNumber: bigint | null;
      }>
    >`SELECT d.id, d."manifestSha256", d."registeredTxId", o."blockNumber"
      FROM "Dossier" d LEFT JOIN "LedgerOutbox" o ON o.id = d."outboxId"
      WHERE d.status = 'REGISTERED' AND d."registeredTxId" IS NOT NULL
        AND NOT EXISTS (SELECT 1 FROM "AnchorLeaf" l WHERE l."refId" = d.id)
      ORDER BY d."registeredAt", d.id
      LIMIT ${MAX_BATCH}`;
    // Audit-log roots recorded on Fabric (spec §11.6: "batch roots also included in public anchoring").
    const audits = await this.db.$queryRaw<
      Array<{
        id: string;
        number: number;
        merkleRoot: string;
        ledgerTxId: string;
        blockNumber: bigint | null;
      }>
    >`SELECT b.id, b.number, b."merkleRoot", b."ledgerTxId", o."blockNumber"
      FROM "AuditBatch" b LEFT JOIN "LedgerOutbox" o ON o.id = b."outboxId"
      WHERE b.status = 'RECORDED' AND b."ledgerTxId" IS NOT NULL
        AND NOT EXISTS (SELECT 1 FROM "AnchorLeaf" l WHERE l."refId" = b.id)
      ORDER BY b.number
      LIMIT ${MAX_BATCH}`;
    const num = (b: bigint | null) => (b === null ? null : Number(b));
    const out: Candidate[] = custody.map((c) => ({
      kind: 'CUSTODY',
      refId: c.id,
      evidenceId: c.evidenceId,
      fields: {
        txId: c.ledgerTxId,
        blockNumber: num(c.blockNumber),
        eventType: c.type,
        evidenceId: c.evidenceId,
        seq: c.seq,
        ...(REGISTERING.has(c.type) ? { sha256: c.sha256 } : {}),
      },
    }));
    for (const d of dossiers)
      out.push({
        kind: 'DOSSIER',
        refId: d.id,
        evidenceId: d.id,
        fields: {
          txId: d.registeredTxId,
          blockNumber: num(d.blockNumber),
          eventType: 'DOSSIER_REGISTERED',
          evidenceId: d.id,
          seq: 0,
          sha256: d.manifestSha256,
        },
      });
    for (const b of audits)
      out.push({
        kind: 'AUDIT_BATCH',
        refId: b.id,
        evidenceId: b.id,
        fields: {
          txId: b.ledgerTxId,
          blockNumber: num(b.blockNumber),
          eventType: 'AUDIT_BATCH_RECORDED',
          evidenceId: b.id,
          seq: b.number,
          sha256: b.merkleRoot,
        },
      });
    return out.slice(0, MAX_BATCH);
  }

  private async countUnanchored() {
    const [r] = await this.db.$queryRaw<Array<{ n: bigint }>>`
      SELECT (SELECT count(*) FROM "CustodyEvent" c
              WHERE c."ledgerTxId" <> '' AND NOT EXISTS (SELECT 1 FROM "AnchorLeaf" l WHERE l."refId" = c.id))
           + (SELECT count(*) FROM "Dossier" d
              WHERE d.status = 'REGISTERED' AND NOT EXISTS (SELECT 1 FROM "AnchorLeaf" l WHERE l."refId" = d.id))
           + (SELECT count(*) FROM "AuditBatch" b
              WHERE b.status = 'RECORDED' AND NOT EXISTS (SELECT 1 FROM "AnchorLeaf" l WHERE l."refId" = b.id))
           AS n`;
    return Number(r?.n ?? 0);
  }

  /** Freezes the next batch: leaves, proofs and root are stored before anything is published. */
  private async build(): Promise<Anchor | null> {
    const cands = await this.candidates();
    if (cands.length === 0) return null;
    const leaves = cands.map((c) => anchorLeaf(c.fields));
    const tree = buildTree(leaves);
    const rows = cands.map((c, i) => ({ c, leaf: leaves[i] ?? '', proof: tree.proofs[i] ?? [] }));
    const blocks = cands.map((c) => c.fields.blockNumber).filter((b): b is number => b !== null);
    return this.db.$transaction(async (tx) => {
      await tx.$executeRaw`SELECT pg_advisory_xact_lock(7101)`;
      const last = await tx.anchor.findFirst({ orderBy: { batchId: 'desc' } });
      const a = await tx.anchor.create({
        data: {
          id: uuidv7(),
          batchId: (last?.batchId ?? 0) + 1,
          merkleRoot: tree.root,
          eventCount: cands.length,
          fromBlock: BigInt(blocks.length ? Math.min(...blocks) : 0),
          toBlock: BigInt(blocks.length ? Math.max(...blocks) : 0),
          network: this.port.network,
          status: 'PENDING',
        },
      });
      await tx.anchorLeaf.createMany({
        data: rows.map(({ c, leaf, proof }, i) => ({
          id: uuidv7(),
          anchorId: a.id,
          idx: i,
          kind: c.kind,
          refId: c.refId,
          evidenceId: c.evidenceId,
          fields: c.fields as unknown as Prisma.InputJsonValue,
          leaf,
          proof: proof as unknown as Prisma.InputJsonValue,
        })),
      });
      this.log.log(`anchor batch ${a.batchId}: ${cands.length} event(s), root ${tree.root}`);
      return a;
    });
  }

  private batch(a: Anchor): AnchorBatch {
    return {
      batchId: a.batchId,
      root: a.merkleRoot,
      fromBlock: Number(a.fromBlock),
      toBlock: Number(a.toBlock),
      eventCount: a.eventCount,
    };
  }

  private portFor(network: string): AnchorPort | null {
    if (network === this.port.network) return this.port;
    if (this.fallback && network === this.fallback.network) return this.fallback;
    return null;
  }

  private update(a: Anchor, data: Prisma.AnchorUpdateInput) {
    return this.db.anchor.update({ where: { id: a.id }, data });
  }

  private async fail(a: Anchor, e: unknown): Promise<Anchor> {
    const msg = (e as Error).message.slice(0, 300);
    if (e instanceof PermanentAnchorError) {
      this.log.error(`anchor batch ${a.batchId} failed: ${msg}`);
      return this.update(a, { status: 'FAILED', lastError: msg, attempts: { increment: 1 } });
    }
    if (a.attempts === 0 || (a.attempts + 1) % 10 === 0)
      this.log.warn(`anchor batch ${a.batchId}: ${a.status} step failed, will retry (${msg})`);
    return this.update(a, { lastError: msg, attempts: { increment: 1 } });
  }

  /** Moves one batch as far as it can go now. */
  private async advance(start: Anchor): Promise<Anchor> {
    let a = start;
    for (let step = 0; step < 4; step++) {
      const before = a.status;
      a = await this.step(a);
      if (a.status === before) break;
    }
    return a;
  }

  private async step(a: Anchor): Promise<Anchor> {
    switch (a.status) {
      case 'PENDING':
        return this.submit(a);
      case 'SUBMITTED':
        return this.confirm(a);
      case 'CONFIRMED':
        return a.network === 'NOOP' ? a : this.record(a);
      case 'RECORDING':
        return this.settleRecord(a);
      default:
        return a;
    }
  }

  private async submit(a: Anchor): Promise<Anchor> {
    const fb = this.fallback;
    const useFallback =
      !!fb && a.network !== fb.network && a.attempts >= FALLBACK_AFTER && !a.txHash;
    const port = useFallback ? fb : this.portFor(a.network);
    if (!port) return this.fail(a, new PermanentAnchorError(`no anchor port for ${a.network}`));
    let s: Submitted;
    try {
      s = await port.submit(this.batch(a));
    } catch (e) {
      return this.fail(a, e);
    }
    if (useFallback)
      this.log.warn(
        `anchor batch ${a.batchId}: primary failed ${a.attempts} times, used ${s.network}`,
      );
    const now = new Date();
    return this.update(a, {
      network: s.network,
      status: s.final ? 'CONFIRMED' : 'SUBMITTED',
      txHash: s.txHash,
      chainId: s.chainId,
      contract: s.contract,
      otsReceipt: s.otsReceipt ? new Uint8Array(s.otsReceipt) : null,
      submittedAt: now,
      confirmedAt: s.final ? now : null,
      lastError: null,
    });
  }

  private async confirm(a: Anchor): Promise<Anchor> {
    const port = this.portFor(a.network);
    if (!port || !a.txHash)
      return this.fail(a, new PermanentAnchorError('submitted batch has no tx or port'));
    try {
      const c = await port.confirm(a.txHash, this.batch(a));
      if (c.state === 'REVERTED')
        return this.fail(a, new PermanentAnchorError(`chain tx ${a.txHash} reverted`));
      if (c.state === 'PENDING') return a;
      this.log.log(`anchor batch ${a.batchId} confirmed in block ${c.blockNumber}`);
      return this.update(a, {
        status: 'CONFIRMED',
        chainBlockNumber: BigInt(c.blockNumber),
        confirmedAt: new Date(),
        lastError: null,
      });
    } catch (e) {
      return this.fail(a, e);
    }
  }

  /** Queues RecordAnchor on Fabric (outbox), then waits for the receipt. */
  private async record(a: Anchor): Promise<Anchor> {
    const updated = await this.db.$transaction(async (tx) => {
      const outboxId = await this.ledger.enqueue(tx, {
        org: 'POLICE',
        fn: 'RecordAnchor',
        payload: {
          id: a.id,
          batchId: a.batchId,
          fromBlock: Number(a.fromBlock),
          toBlock: Number(a.toBlock),
          eventCount: a.eventCount,
          merkleRoot: a.merkleRoot,
          network: a.network,
          externalTxHash: a.txHash ?? '',
        },
      });
      return tx.anchor.update({ where: { id: a.id }, data: { status: 'RECORDING', outboxId } });
    });
    return this.settleRecord(updated);
  }

  private async settleRecord(a: Anchor): Promise<Anchor> {
    if (!a.outboxId) return a;
    const row = await this.ledger.settle(a.outboxId);
    if (row.state === 'FAILED')
      return this.fail(
        a,
        new PermanentAnchorError(`ledger refused RecordAnchor: ${row.lastError ?? 'unknown'}`),
      );
    return this.db.anchor.findUniqueOrThrow({ where: { id: a.id } });
  }
}
