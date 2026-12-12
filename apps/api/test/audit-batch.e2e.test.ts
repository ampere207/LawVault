// Audit batches (spec §11.6): runs of the append-only audit log become Merkle roots, recorded on the ledger
// (mock with the chaincode's rules), checkable later, and included in public anchoring.
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { resetConfig } from '../src/common/config';
import { rootFromProof, type MerkleStep } from '../src/modules/anchoring/merkle';
import { AuditBatchService, auditRoot } from '../src/modules/audit/audit-batch.service';
import { LedgerPort } from '../src/modules/ledger/ports';
import type { MockLedger } from '../src/modules/ledger/mock-ledger';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
let n = 0;

function call(who: string, method: 'GET' | 'POST', path: string) {
  return env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `audit-batch-${Date.now()}-${n++}` } : {}),
    },
  });
}

interface Batch {
  id: string;
  number: number;
  fromSeq: string;
  toSeq: string;
  eventCount: number;
  merkleRoot: string;
  status: string;
  ledgerTxId: string | null;
}

/** Runs SQL as the database owner with the table's guard trigger off, as an attacker with DB access could. */
async function bypassGuard(sql: string) {
  await env.db.$transaction([
    env.db.$executeRawUnsafe('ALTER TABLE "AuditEvent" DISABLE TRIGGER audit_event_append_only'),
    env.db.$executeRawUnsafe(sql),
    env.db.$executeRawUnsafe('ALTER TABLE "AuditEvent" ENABLE TRIGGER audit_event_append_only'),
  ]);
}

let first: Batch;

beforeAll(async () => {
  env = await startEnv();
  for (const u of ['meera.investigator', 'rohan.supervisor', 'suresh.admin'])
    tokens[u] = (await signIn(env, u)).accessToken;
}, 300_000);
afterAll(async () => env?.stop());

describe('audit batches (spec §11.6)', () => {
  it('only the system admin lists, runs and verifies them; refusals are audited', async () => {
    for (const who of ['meera.investigator', 'rohan.supervisor']) {
      expect((await call(who, 'GET', '/audit/batches')).statusCode, who).toBe(403);
      expect((await call(who, 'POST', '/audit/batches/run')).statusCode, who).toBe(403);
      expect(
        (await call(who, 'GET', '/audit/batches/0193a1b2-0000-7000-8000-000000000001/verify'))
          .statusCode,
        who,
      ).toBe(403);
    }
    expect(
      await env.db.auditEvent.count({ where: { action: 'audit.view', result: 'DENY' } }),
    ).toBeGreaterThanOrEqual(6);
    const list = await call('suresh.admin', 'GET', '/audit/batches');
    expect(list.statusCode, list.body).toBe(200);
    expect(list.json()).toMatchObject({ items: [] });
    expect(list.json().unbatchedEvents).toBeGreaterThan(0);
  });

  it('cuts every waiting event into a batch, records the root on the ledger and stamps the events', async () => {
    const waiting = await env.db.auditEvent.count();
    const r = await call('suresh.admin', 'POST', '/audit/batches/run');
    expect(r.statusCode, r.body).toBe(200);
    const batches = (r.json() as { batches: Batch[] }).batches;
    expect(batches).toHaveLength(1);
    first = required(batches[0], 'batch');
    // The run's own audit entry is written before the cut, so it is inside.
    expect(first).toMatchObject({ number: 1, fromSeq: '1', eventCount: waiting + 1 });
    const stored = await env.db.auditBatch.findUniqueOrThrow({ where: { id: first.id } });
    expect(stored.status).toBe('RECORDED');
    expect(stored.ledgerTxId).toBeTruthy();
    const events = await env.db.auditEvent.findMany({
      where: { seq: { gte: stored.fromSeq, lte: stored.toSeq } },
      orderBy: { seq: 'asc' },
    });
    expect(events.every((e) => e.batchId === first.id)).toBe(true);
    expect(auditRoot(events.map((e) => e.eventHash))).toBe(first.merkleRoot);
    const later = await env.db.auditEvent.findFirst({ where: { seq: { gt: stored.toSeq } } });
    expect(later?.batchId ?? null).toBeNull();

    const v = await call('suresh.admin', 'GET', `/audit/batches/${first.id}/verify`);
    expect(v.statusCode, v.body).toBe(200);
    expect(v.json()).toMatchObject({
      valid: true,
      rootMatches: true,
      eventsFound: first.eventCount,
      chain: { valid: true, firstBrokenSeq: null },
      ledger: { state: 'MATCHES', merkleRoot: first.merkleRoot },
    });
  });

  it('the next batch starts right after the last one; nothing waiting means no batch', async () => {
    const svc = env.app.get(AuditBatchService);
    const r = await call('suresh.admin', 'POST', '/audit/batches/run');
    const [second] = (r.json() as { batches: Batch[] }).batches;
    expect(second).toBeDefined();
    expect(BigInt(required(second, 'second').fromSeq)).toBe(BigInt(first.toSeq) + 1n);
    expect(await svc.cycle(true)).toEqual([]);
  });

  it('cuts on size alone when AUDIT_BATCH_SIZE events are waiting, in contiguous runs', async () => {
    const svc = env.app.get(AuditBatchService);
    process.env['AUDIT_BATCH_SIZE'] = '3';
    resetConfig();
    try {
      for (let i = 0; i < 7; i++) await call('rohan.supervisor', 'GET', '/audit/batches'); // 7 denials
      const cut = await svc.cycle(false);
      expect(cut.map((b) => b.eventCount)).toEqual([3, 3]);
      const [a, b] = cut;
      expect(required(b, 'b').fromSeq).toBe(required(a, 'a').toSeq + 1n);
      // One event left: below the size, and the interval is off here, so it waits.
      expect(await svc.cycle(false)).toEqual([]);
    } finally {
      delete process.env['AUDIT_BATCH_SIZE'];
      resetConfig();
    }
  });

  it('range and root are frozen; batches are never removed', async () => {
    await expect(
      env.db.auditBatch.update({ where: { id: first.id }, data: { merkleRoot: '0'.repeat(64) } }),
    ).rejects.toThrow(/frozen/);
    await expect(
      env.db.auditBatch.update({ where: { id: first.id }, data: { toSeq: 1n } }),
    ).rejects.toThrow(/frozen/);
    await expect(env.db.auditBatch.delete({ where: { id: first.id } })).rejects.toThrow(
      /never removed/,
    );
  });

  it('an unreachable ledger is reported as unavailable, not as a mismatch', async () => {
    const ledger = env.app.get(LedgerPort) as MockLedger;
    ledger.down = true;
    try {
      const v = (await call('suresh.admin', 'GET', `/audit/batches/${first.id}/verify`)).json();
      expect(v).toMatchObject({
        rootMatches: true,
        ledger: { state: 'UNAVAILABLE' },
        valid: false,
      });
    } finally {
      ledger.down = false;
    }
  });

  it('the recorded root goes into public anchoring with a proof back to the anchor root', async () => {
    const r = await call('suresh.admin', 'POST', '/admin/anchors/run');
    expect(r.statusCode, r.body).toBe(200);
    const anchor = r.json().anchor as { batchId: number; merkleRoot: string };
    const leaf = await env.db.anchorLeaf.findUniqueOrThrow({ where: { refId: first.id } });
    expect(leaf.kind).toBe('AUDIT_BATCH');
    expect(leaf.fields).toMatchObject({
      eventType: 'AUDIT_BATCH_RECORDED',
      seq: 1,
      sha256: first.merkleRoot,
    });
    const p = await env.app.inject({
      method: 'GET',
      url: `/api/v1/public/anchors/${anchor.batchId}/proof/${leaf.leaf}`,
    });
    expect(p.statusCode, p.body).toBe(200);
    expect(rootFromProof(leaf.leaf, p.json().proof as MerkleStep[])).toBe(anchor.merkleRoot);
    // The anchor list says what the leaves are, so the Anchors page can label audit-batch roots.
    const list = (await call('suresh.admin', 'GET', '/anchors')).json() as {
      items: Array<{ batchId: number; leafKinds: { auditBatch: number } | null }>;
    };
    const row = list.items.find((a) => a.batchId === anchor.batchId);
    expect(row?.leafKinds?.auditBatch).toBeGreaterThanOrEqual(1);
  });

  it('an edited event breaks the chain; a removed one changes the root', async () => {
    const victim = await env.db.auditEvent.findFirstOrThrow({
      where: { seq: { gt: BigInt(first.fromSeq) + 1n, lte: BigInt(first.toSeq) } },
      orderBy: { seq: 'asc' },
    });
    await bypassGuard(
      `UPDATE "AuditEvent" SET "reason" = 'rewritten' WHERE seq = ${victim.seq.toString()}`,
    );
    let v = (await call('suresh.admin', 'GET', `/audit/batches/${first.id}/verify`)).json();
    expect(v).toMatchObject({
      valid: false,
      chain: { valid: false, firstBrokenSeq: victim.seq.toString() },
      // The stored eventHash was left alone, so the root still agrees: the chain check is what catches this.
      rootMatches: true,
      ledger: { state: 'MATCHES' },
    });

    await bypassGuard(`DELETE FROM "AuditEvent" WHERE seq = ${victim.seq.toString()}`);
    v = (await call('suresh.admin', 'GET', `/audit/batches/${first.id}/verify`)).json();
    expect(v).toMatchObject({
      valid: false,
      rootMatches: false,
      eventsFound: first.eventCount - 1,
    });
    expect(v.recomputedRoot).not.toBe(first.merkleRoot);
  });
});
