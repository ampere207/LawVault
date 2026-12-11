// P3.7 acceptance (E10 conditions): an outage, a missing object and a corrupt copy are detected as three distinct
// states; recovery needs a second supervisor, copies a verified ciphertext, quarantines the bad copy without
// overwriting it, and is recorded on the ledger and in the audit log. In-memory stores stand in for IPFS and S3
// (`make eval-E10` runs the same conditions against the live stack).
import { createHash, randomBytes } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it, vi } from 'vitest';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import type { MemoryStore } from '../src/modules/storage/memory';
import { KeyService, PRIMARY_STORE, REPLICA_STORE } from '../src/modules/storage/ports';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
let n = 0;
const sha = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');
let ipfs: MemoryStore;
let s3: MemoryStore;

function call(who: string, method: 'GET' | 'POST', path: string, payload?: unknown) {
  return env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `res-${Date.now()}-${n++}` } : {}),
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });
}

async function upload(caseId: string) {
  const bytes = randomBytes(3000);
  const init = await call('meera.investigator', 'POST', `/cases/${caseId}/uploads`, {
    filename: `r-${n}.jpg`,
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: 'item',
  });
  expect(init.statusCode, init.body).toBe(201);
  const id = (init.json() as { id: string }).id;
  const p = await env.app.inject({
    method: 'PATCH',
    url: `/api/v1/uploads/tus/${id}`,
    headers: {
      authorization: `Bearer ${required(tokens['meera.investigator'], 'meera')}`,
      'tus-resumable': '1.0.0',
      'content-type': 'application/offset+octet-stream',
      'upload-offset': '0',
    },
    payload: bytes,
  });
  expect(p.statusCode, p.body).toBe(204);
  await env.app.get(IngestService).idle();
  await env.app.get(LedgerService).drain();
  const evidenceId = (
    (await call('meera.investigator', 'GET', `/uploads/${id}`)).json() as { evidenceId: string }
  ).evidenceId;
  const copies = await env.db.storageObject.findMany({ where: { evidenceId } });
  const of = (b: string) =>
    required(
      copies.find((c) => c.backend === b),
      b,
    );
  return { evidenceId, ipfs: of('IPFS'), s3: of('S3') };
}

const scan = async (kind: 'AVAILABILITY' | 'INTEGRITY') => {
  const r = await call('suresh.admin', 'POST', '/admin/resilience/scan', { kind });
  expect(r.statusCode, r.body).toBe(200);
  return r.json() as { unavailable: number; missing: number; corrupt: number; healthy: number };
};
const stateOf = async (id: string) =>
  (await env.db.storageObject.findUniqueOrThrow({ where: { id } })).state;

let caseId = '';
let a: Awaited<ReturnType<typeof upload>>;
let b: Awaited<ReturnType<typeof upload>>;

beforeAll(async () => {
  env = await startEnv();
  for (const u of [
    'meera.investigator',
    'arjun.analyst',
    'suresh.admin',
    'kavya.supervisor',
    'rohan.supervisor',
  ])
    tokens[u] = (await signIn(env, u)).accessToken;
  ipfs = env.app.get(PRIMARY_STORE);
  s3 = env.app.get(REPLICA_STORE);
  caseId = (
    await call('meera.investigator', 'POST', '/cases', {
      title: 'Resilience',
      policeStation: 'Mandi PS',
      offenceSections: ['BNS 303(2)'],
    })
  ).json().id as string;
  a = await upload(caseId);
  b = await upload(caseId);
}, 300_000);
afterAll(async () => env?.stop());

describe('resilience monitor (P3.7)', () => {
  it('supervisors and admins see the dashboard; case roles do not', async () => {
    for (const who of ['meera.investigator', 'arjun.analyst'])
      expect((await call(who, 'GET', '/admin/resilience')).statusCode, who).toBe(403);
    expect(
      (await call('meera.investigator', 'POST', '/admin/resilience/scan', { kind: 'INTEGRITY' }))
        .statusCode,
    ).toBe(403);
    const d = await call('kavya.supervisor', 'GET', '/admin/resilience');
    expect(d.statusCode, d.body).toBe(200);
  });

  it('a clean store is healthy on both scans', async () => {
    expect(await scan('AVAILABILITY')).toMatchObject({ unavailable: 0, missing: 0, corrupt: 0 });
    const i = await scan('INTEGRITY');
    expect(i).toMatchObject({ healthy: 4, corrupt: 0 });
    const so = await env.db.storageObject.findUniqueOrThrow({ where: { id: a.s3.id } });
    expect(so.lastVerifiedAt).toBeTruthy();
  });

  it('an outage is UNAVAILABLE, is not recoverable, and clears when the backend returns', async () => {
    ipfs.down = true;
    expect(await scan('AVAILABILITY')).toMatchObject({ unavailable: 2, missing: 0, corrupt: 0 });
    expect(await stateOf(a.ipfs.id)).toBe('UNAVAILABLE');
    expect(await stateOf(a.s3.id)).toBe('HEALTHY');
    const r = await call('kavya.supervisor', 'POST', '/admin/resilience/recoveries', {
      storageObjectId: a.ipfs.id,
      reason: 'IPFS outage',
    });
    expect(r.statusCode).toBe(409);
    expect(r.json().code).toBe('NOT_RECOVERABLE');
    ipfs.down = false;
    await scan('AVAILABILITY');
    expect(await stateOf(a.ipfs.id)).toBe('HEALTHY');
  });

  it('a missing object and a corrupt copy are separate states', async () => {
    s3.objects.delete(a.s3.locator);
    s3.tamper(b.s3.locator);
    const av = await scan('AVAILABILITY');
    expect(av).toMatchObject({ missing: 1, corrupt: 0 });
    expect(await stateOf(a.s3.id)).toBe('MISSING');
    // Presence alone cannot see corruption: only the integrity scan does.
    expect(await stateOf(b.s3.id)).toBe('HEALTHY');
    expect(await scan('INTEGRITY')).toMatchObject({ missing: 1, corrupt: 1 });
    expect(await stateOf(b.s3.id)).toBe('CORRUPT');
    const d = (await call('suresh.admin', 'GET', '/admin/resilience')).json();
    expect(d.grid.find((g: { backend: string }) => g.backend === 'S3')).toMatchObject({
      healthy: 0,
      missing: 1,
      corrupt: 1,
    });
    expect(d.problems.map((p: { state: string }) => p.state).sort()).toEqual([
      'CORRUPT',
      'MISSING',
    ]);
    expect(d.problems.every((p: { recoverable: boolean }) => p.recoverable)).toBe(true);
    const checks = await env.db.integrityCheck.findMany({
      where: { storageObjectId: b.s3.id, trigger: 'MANUAL', result: 'FAIL' },
    });
    expect(checks[0]?.detail).toBe('CORRUPT');
    // P4.2: each condition is its own in-app alert (spec §11.7), content-free, for supervisors and admins.
    const alerts = (await call('kavya.supervisor', 'GET', '/alerts?status=all')).json() as {
      items: { kind: string; severity: string; evidenceId: string | null; message: string }[];
    };
    const byKind = (k: string) => alerts.items.filter((x) => x.kind === k);
    expect(byKind('STORAGE_UNAVAILABLE')[0]?.severity).toBe('WARN');
    expect(byKind('OBJECT_MISSING')[0]).toMatchObject({
      severity: 'HIGH',
      evidenceId: a.evidenceId,
    });
    expect(byKind('INTEGRITY_MISMATCH')[0]).toMatchObject({
      severity: 'CRITICAL',
      evidenceId: b.evidenceId,
    });
    // Integrity FAIL also goes to the case lead (spec §11.7); storage availability alerts do not.
    const ev = await env.db.evidence.findUniqueOrThrow({
      where: { id: required(b.evidenceId, 'b') },
      include: { case: { select: { leadUserId: true } } },
    });
    const lead = await env.db.user.findUniqueOrThrow({ where: { id: ev.case.leadUserId } });
    expect(lead.username).toBe('meera.investigator');
    const mine = (await call('meera.investigator', 'GET', '/alerts?status=all')).json() as {
      items: { kind: string; evidenceId: string | null }[];
    };
    expect(mine.items.map((x) => [x.kind, x.evidenceId])).toEqual([
      ['INTEGRITY_MISMATCH', b.evidenceId],
    ]);
  });

  it('recovery needs a second supervisor and restores the missing copy', async () => {
    const req = await call('suresh.admin', 'POST', '/admin/resilience/recoveries', {
      storageObjectId: a.s3.id,
      reason: 'Replica object missing after scan',
    });
    expect(req.statusCode, req.body).toBe(201);
    const id = req.json().id as string;
    expect(req.json()).toMatchObject({ status: 'PENDING', condition: 'MISSING' });
    // An admin may ask but not approve; the requester may not approve their own request.
    expect(
      (await call('suresh.admin', 'POST', `/admin/resilience/recoveries/${id}/approve`, {}))
        .statusCode,
    ).toBe(403);
    const ok = await call(
      'kavya.supervisor',
      'POST',
      `/admin/resilience/recoveries/${id}/approve`,
      {
        note: 'Checked',
      },
    );
    expect(ok.statusCode, ok.body).toBe(200);
    const r = ok.json();
    expect(r).toMatchObject({ status: 'EXECUTED', recoveredSha256: a.s3.ciphertextSha256 });
    expect(r.decidedBy.username).toBe('kavya.supervisor');
    const fresh = await env.db.storageObject.findUniqueOrThrow({
      where: { id: r.newStorageObjectId },
    });
    expect(fresh).toMatchObject({
      state: 'HEALTHY',
      backend: 'S3',
      ciphertextSha256: a.s3.ciphertextSha256,
    });
    expect(fresh.locator).not.toBe(a.s3.locator);
    const old = await env.db.storageObject.findUniqueOrThrow({ where: { id: a.s3.id } });
    expect(old.quarantinedAt).toBeTruthy();
    expect(old.replacedById).toBe(fresh.id);
    const ev = await env.db.custodyEvent.findFirst({
      where: { evidenceId: a.evidenceId, type: 'RECOVERED_FROM_REPLICA' },
    });
    expect(ev?.ledgerTxId).toBeTruthy();
    expect(
      await env.db.auditEvent.findFirst({
        where: { action: 'resilience.recover', resourceId: id },
      }),
    ).toBeTruthy();
    // Decided once: no second decision.
    expect(
      (
        await call('rohan.supervisor', 'POST', `/admin/resilience/recoveries/${id}/reject`, {})
      ).json().code,
    ).toBe('ALREADY_DECIDED');
  });

  it('the requester cannot approve; a corrupt copy is quarantined as found, never overwritten', async () => {
    const corruptBytes = Buffer.from(required(s3.objects.get(b.s3.locator), 'corrupt object'));
    const req = await call('kavya.supervisor', 'POST', '/admin/resilience/recoveries', {
      storageObjectId: b.s3.id,
      reason: 'Replica hash mismatch',
    });
    const id = req.json().id as string;
    const self = await call(
      'kavya.supervisor',
      'POST',
      `/admin/resilience/recoveries/${id}/approve`,
      {},
    );
    expect(self.statusCode).toBe(403);
    expect(self.json().code).toBe('SELF_APPROVAL');
    const ok = await call(
      'rohan.supervisor',
      'POST',
      `/admin/resilience/recoveries/${id}/approve`,
      {},
    );
    expect(ok.json()).toMatchObject({ status: 'EXECUTED', condition: 'CORRUPT' });
    expect(s3.objects.get(b.s3.locator)?.equals(corruptBytes)).toBe(true);
    expect(await scan('INTEGRITY')).toMatchObject({ healthy: 4, missing: 0, corrupt: 0 });
    expect((await call('suresh.admin', 'GET', '/admin/resilience')).json().problems).toEqual([]);
  });

  it('with no healthy copy left, nothing is recovered and nothing is overwritten', async () => {
    const c = await upload(caseId);
    ipfs.objects.delete(c.ipfs.locator);
    s3.objects.delete(c.s3.locator);
    await scan('AVAILABILITY');
    const r = await call('suresh.admin', 'POST', '/admin/resilience/recoveries', {
      storageObjectId: c.s3.id,
      reason: 'Both copies gone',
    });
    expect(r.statusCode).toBe(409);
    expect(r.json().code).toBe('NO_HEALTHY_COPY');
  });

  it('a key service that cannot release the key is KEY_UNAVAILABLE, not an integrity failure', async () => {
    const c = await upload(caseId);
    const keys = env.app.get(KeyService);
    const spy = vi
      .spyOn(keys, 'unwrap')
      .mockRejectedValueOnce(new Error('Vault POST transit/decrypt/case-x failed: 400'));
    const r = await call('meera.investigator', 'GET', `/evidence/${c.evidenceId}/content`);
    spy.mockRestore();
    expect(r.statusCode, r.body).toBe(503);
    expect(r.json()).toMatchObject({ code: 'KEY_UNAVAILABLE' });
    const ev = await env.db.evidence.findUniqueOrThrow({ where: { id: c.evidenceId } });
    expect(ev.integrity).not.toBe('MISMATCH');
    expect(await stateOf(c.ipfs.id)).toBe('HEALTHY');
    expect(
      (await call('meera.investigator', 'GET', `/evidence/${c.evidenceId}/content`)).statusCode,
    ).toBe(200);
  });

  it('a decided recovery request cannot be edited or deleted', async () => {
    const r = await env.db.recoveryRequest.findFirstOrThrow({ where: { status: 'EXECUTED' } });
    await expect(
      env.db.recoveryRequest.update({ where: { id: r.id }, data: { status: 'REJECTED' } }),
    ).rejects.toThrow(/already decided/);
    await expect(env.db.recoveryRequest.delete({ where: { id: r.id } })).rejects.toThrow(
      /permanent/,
    );
  });
});
