// P1.2 acceptance: upload → stored encrypted on both backends; DEK never in logs; viewing re-hashes and shows a
// verified seal (the server serves only fully verified copies; the client re-hashes against X-Evidence-Sha256).
import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import type { MockLedger } from '../src/modules/ledger/mock-ledger';
import { LedgerPort } from '../src/modules/ledger/ports';
import type { MemoryKeyService, MemoryStore } from '../src/modules/storage/memory';
import { KeyService, PRIMARY_STORE, REPLICA_STORE } from '../src/modules/storage/ports';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
const api = (path: string) => `/api/v1${path}`;
const sha = (b: Buffer) => createHash('sha256').update(b).digest('hex');
let idem = 0;
const key = () => `test-key-${Date.now()}-${idem++}`;

async function call(
  who: string,
  method: 'GET' | 'POST' | 'PATCH' | 'DELETE' | 'HEAD',
  path: string,
  payload?: unknown,
  headers: Record<string, string> = {},
) {
  return env.app.inject({
    method,
    url: api(path),
    headers: {
      authorization: `Bearer ${required(tokens[who], `token for ${who}`)}`,
      ...(method === 'POST' ? { 'idempotency-key': key() } : {}),
      ...headers,
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });
}

const tus = (who: string, method: 'HEAD' | 'PATCH', id: string, offset?: number, body?: Buffer) =>
  env.app.inject({
    method,
    url: api(`/uploads/tus/${id}`),
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      'tus-resumable': '1.0.0',
      ...(method === 'PATCH'
        ? { 'content-type': 'application/offset+octet-stream', 'upload-offset': String(offset) }
        : {}),
    },
    ...(body ? { payload: body } : {}),
  });

const userId = async (username: string) =>
  (await env.db.user.findUniqueOrThrow({ where: { username } })).id;

async function createCase(who = 'meera.investigator', extra: Record<string, unknown> = {}) {
  const r = await call(who, 'POST', '/cases', {
    title: 'Theft at Koramangala',
    policeStation: 'Koramangala PS',
    offenceSections: ['BNS 303(2)'],
    ...extra,
  });
  expect(r.statusCode, r.body).toBe(201);
  return r.json() as { id: string; code: string };
}

/** Full web-upload flow: declare → tus PATCH (in two parts) → wait for finalize. */
async function upload(
  who: string,
  caseId: string,
  bytes: Buffer,
  declared?: Partial<{ sha256: string }>,
) {
  const init = await call(who, 'POST', `/cases/${caseId}/uploads`, {
    filename: 'cctv-frame.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: declared?.sha256 ?? sha(bytes),
    title: 'CCTV still, gate 2',
  });
  expect(init.statusCode, init.body).toBe(201);
  const s = init.json() as { id: string; uploadUrl: string; state: string };
  if (bytes.length > 0) {
    const half = Math.floor(bytes.length / 2);
    const p1 = await tus(who, 'PATCH', s.id, 0, bytes.subarray(0, half));
    expect(p1.statusCode, p1.body).toBe(204);
    expect(p1.headers['upload-offset']).toBe(String(half));
    const p2 = await tus(who, 'PATCH', s.id, half, bytes.subarray(half));
    expect(p2.statusCode, p2.body).toBe(204);
  }
  await env.app.get(IngestService).idle();
  await env.app.get(LedgerService).drain();
  const done = await call(who, 'GET', `/uploads/${s.id}`);
  return done.json() as {
    id: string;
    state: string;
    evidenceId: string | null;
    failureCode: string | null;
  };
}

const primary = () => env.app.get<MemoryStore>(PRIMARY_STORE);
const replica = () => env.app.get<MemoryStore>(REPLICA_STORE);

beforeAll(async () => {
  env = await startEnv();
  for (const u of [
    'meera.investigator',
    'ravi.officer',
    'arjun.analyst',
    'kavya.supervisor',
    'rohan.supervisor',
    'suresh.admin',
  ])
    tokens[u] = (await signIn(env, u)).accessToken;
}, 300_000);
afterAll(async () => env?.stop());

describe('cases', () => {
  it('opens a case with a per-year code and makes the creator its lead', async () => {
    const c = await createCase();
    expect(c.code).toMatch(/^LV-CASE-\d{4}-\d{4}$/);
    const second = await createCase();
    const n = (code: string) => Number(code.split('-').at(-1));
    expect(n(second.code)).toBe(n(c.code) + 1);

    const detail = (await call('meera.investigator', 'GET', `/cases/${c.id}`)).json();
    expect(detail).toMatchObject({ myRole: 'LEAD', org: 'POLICE', evidenceCount: 0 });
    expect(detail.can).toEqual({
      manageMembers: true,
      upload: true,
      edit: true,
      viewCompliance: true,
      generateDossier: true,
    });

    const list = (await call('meera.investigator', 'GET', '/cases')).json() as {
      items: Array<{ id: string }>;
    };
    expect(list.items.map((i) => i.id)).toContain(c.id);
  });

  it('denies (and audits) non-members, field officers creating cases, and admins', async () => {
    const c = await createCase();
    const r = await call('ravi.officer', 'GET', `/cases/${c.id}`);
    expect(r.statusCode).toBe(403);
    expect(r.json()).toMatchObject({ code: 'FORBIDDEN', reason: 'NOT_CASE_MEMBER' });
    const denied = await env.db.auditEvent.findFirst({
      where: { action: 'case.view', caseId: c.id, result: 'DENY' },
    });
    expect(denied?.reason).toBe('NOT_CASE_MEMBER');

    expect(
      (await call('ravi.officer', 'POST', '/cases', { title: 'x', policeStation: 'y' })).statusCode,
    ).toBe(403);
    expect((await call('suresh.admin', 'GET', `/cases/${c.id}`)).statusCode).toBe(403);
    expect((await call('meera.investigator', 'GET', `/cases/${randomUuid()}`)).statusCode).toBe(
      404,
    );
  });

  it('lets the lead manage members, keeps history, and protects the lead', async () => {
    const c = await createCase();
    const ravi = await userId('ravi.officer');
    const candidates = (
      await call('meera.investigator', 'GET', `/cases/${c.id}/member-candidates`)
    ).json() as {
      items: Array<{ username: string }>;
    };
    expect(candidates.items.map((i) => i.username)).toContain('ravi.officer');
    expect(candidates.items.map((i) => i.username)).not.toContain('suresh.admin');
    expect(candidates.items.map((i) => i.username)).not.toContain('meera.investigator');

    const add = await call('meera.investigator', 'POST', `/cases/${c.id}/members`, {
      userId: ravi,
      caseRole: 'MEMBER',
    });
    expect(add.statusCode, add.body).toBe(201);
    expect(add.json()).toMatchObject({ caseRole: 'MEMBER', user: { username: 'ravi.officer' } });
    const again = await call('meera.investigator', 'POST', `/cases/${c.id}/members`, {
      userId: ravi,
      caseRole: 'MEMBER',
    });
    expect(again.json()).toMatchObject({ code: 'ALREADY_MEMBER' });
    const admin = await call('meera.investigator', 'POST', `/cases/${c.id}/members`, {
      userId: await userId('suresh.admin'),
      caseRole: 'MEMBER',
    });
    expect(admin.json()).toMatchObject({ code: 'USER_NOT_ELIGIBLE' });

    // A member who is not the lead cannot manage members.
    const byRavi = await call('ravi.officer', 'POST', `/cases/${c.id}/members`, {
      userId: await userId('kavya.supervisor'),
      caseRole: 'MEMBER',
    });
    expect(byRavi.statusCode).toBe(403);

    expect((await call('ravi.officer', 'GET', `/cases/${c.id}`)).statusCode).toBe(200);
    const lead = await call(
      'meera.investigator',
      'DELETE',
      `/cases/${c.id}/members/${await userId('meera.investigator')}`,
    );
    expect(lead.json()).toMatchObject({ code: 'CANNOT_REMOVE_LEAD' });
    expect(
      (await call('meera.investigator', 'DELETE', `/cases/${c.id}/members/${ravi}`)).statusCode,
    ).toBe(204);
    expect((await call('ravi.officer', 'GET', `/cases/${c.id}`)).statusCode).toBe(403);
    const history = await env.db.caseMember.findMany({ where: { caseId: c.id, userId: ravi } });
    expect(history).toHaveLength(1);
    expect(history[0]?.removedAt).not.toBeNull();
  });

  it('lets an org supervisor edit a case they are not a member of', async () => {
    const c = await createCase();
    const r = await call('kavya.supervisor', 'PATCH', `/cases/${c.id}`, {
      status: 'UNDER_INVESTIGATION',
    });
    expect(r.statusCode, r.body).toBe(200);
    expect(r.json()).toMatchObject({ status: 'UNDER_INVESTIGATION', myRole: null });
  });
});

describe('web upload → encrypted on both backends → verified read', () => {
  it('stores LVENC1 ciphertext on IPFS and S3, read back and verified, and never the plaintext or the DEK', async () => {
    const c = await createCase();
    const bytes = randomBytes(300_000);
    const done = await upload('meera.investigator', c.id, bytes);
    expect(done, JSON.stringify(done)).toMatchObject({ state: 'DONE', failureCode: null });
    const evidenceId = required(done.evidenceId, 'evidenceId');

    const ev = (await call('meera.investigator', 'GET', `/evidence/${evidenceId}`)).json();
    expect(ev).toMatchObject({
      code: expect.stringMatching(/^LV-EV-\d{4}-\d{6}$/),
      // Registered on the (mock) ledger once the RegisterEvidence outbox row committed.
      status: 'IN_CUSTODY',
      integrity: 'VERIFIED',
      onLedger: true,
      holderOrg: 'POLICE',
      sha256: sha(bytes),
      sizeBytes: bytes.length,
      mediaType: 'IMAGE',
      source: 'WEB_UPLOAD',
      metadata: {
        capturedAt: null,
        // The test stack runs without a TSA (TSA_URL unset), so the missing timestamp is flagged, never invented.
        missingFields: ['capturedAt', 'location', 'tsaToken'],
        receivedAt: { source: 'SERVER' },
      },
      can: { viewContent: true, verify: true },
    });
    expect(ev.storage).toHaveLength(2);
    expect(ev.storage[0]).toMatchObject({ backend: 'IPFS', isPrimary: true, state: 'HEALTHY' });
    expect(ev.storage[1]).toMatchObject({ backend: 'S3', isPrimary: false, state: 'HEALTHY' });
    expect(ev.storage[1].locator).toMatch(
      new RegExp(`^sha256/${sha(bytes)}/[0-9a-f-]{36}\\.lvenc$`),
    );
    expect(
      ev.recentChecks.map((x: { trigger: string; result: string }) => `${x.trigger}:${x.result}`),
    ).toEqual(['INGEST:PASS', 'INGEST:PASS']);

    // Same ciphertext on both backends; it is LVENC1 and contains neither plaintext nor DEK.
    const onIpfs = required(primary().objects.get(ev.storage[0].locator), 'ipfs object');
    const onS3 = required(replica().objects.get(ev.storage[1].locator), 's3 object');
    expect(onIpfs.equals(onS3)).toBe(true);
    expect(sha(onIpfs)).toBe(ev.storage[0].ciphertextSha256);
    expect(JSON.parse(onIpfs.subarray(4, 4 + onIpfs.readUInt32BE(0)).toString())).toMatchObject({
      fmt: 'LVENC1',
    });
    expect(onIpfs.includes(bytes.subarray(1000, 1064))).toBe(false);

    const so = await env.db.storageObject.findFirstOrThrow({
      where: { evidenceId, isPrimary: true },
    });
    expect(so.dekWrapped).toMatch(/^vault:v1:/);
    const dek = await env.app.get<MemoryKeyService>(KeyService).unwrap(c.id, so.dekWrapped);
    expect(onIpfs.includes(dek)).toBe(false);
    const audit = await env.db.auditEvent.findMany({ where: { caseId: c.id } });
    const blob = JSON.stringify(audit, (_k, v: unknown) => (typeof v === 'bigint' ? String(v) : v));
    for (const form of [dek.toString('base64'), dek.toString('hex'), so.dekWrapped])
      expect(blob).not.toContain(form);
    expect(audit.filter((a) => a.action === 'KEY_RELEASE').map((a) => a.reason)).toContain(
      'INGEST_SEAL',
    );

    // Viewing: verified server-side, bytes identical, fingerprint header for the client's own re-hash.
    const content = await call('meera.investigator', 'GET', `/evidence/${evidenceId}/content`);
    expect(content.statusCode).toBe(200);
    expect(content.headers['x-evidence-sha256']).toBe(sha(bytes));
    expect(content.headers['x-served-from']).toBe('IPFS');
    expect(content.headers['cache-control']).toBe('no-store');
    expect(sha(content.rawPayload)).toBe(sha(bytes));
    expect(content.headers['accept-ranges']).toBe('bytes');
    expect(content.headers.etag).toBe(`"${sha(bytes)}"`);
    const access = await env.db.integrityCheck.findMany({
      where: { evidenceId, trigger: 'ON_ACCESS' },
    });
    expect(access.map((a) => a.result)).toEqual(['PASS']);

    // Ranges (video seeking): exact bytes after the same full verification; bad ranges never release the key.
    const url = `/evidence/${evidenceId}/content`;
    const part = await call('meera.investigator', 'GET', url, undefined, {
      range: 'bytes=1000-1063',
    });
    expect(part.statusCode).toBe(206);
    expect(part.headers['content-range']).toBe(`bytes 1000-1063/${bytes.length}`);
    expect(part.headers['content-length']).toBe('64');
    expect(part.rawPayload.equals(bytes.subarray(1000, 1064))).toBe(true);
    expect(part.headers['x-evidence-sha256']).toBe(sha(bytes));

    const tail = await call('meera.investigator', 'GET', url, undefined, { range: 'bytes=-10' });
    expect(tail.statusCode).toBe(206);
    expect(tail.rawPayload.equals(bytes.subarray(bytes.length - 10))).toBe(true);

    const stale = await call('meera.investigator', 'GET', url, undefined, {
      range: 'bytes=0-9',
      'if-range': '"not-this-file"',
    });
    expect(stale.statusCode).toBe(200);
    expect(sha(stale.rawPayload)).toBe(sha(bytes));

    const releasesBefore = await env.db.auditEvent.count({
      where: { caseId: c.id, action: 'KEY_RELEASE' },
    });
    const past = await call('meera.investigator', 'GET', url, undefined, {
      range: `bytes=${bytes.length}-`,
    });
    expect(past.statusCode).toBe(416);
    expect(past.json<{ code: string }>().code).toBe('RANGE_NOT_SATISFIABLE');
    expect(past.headers['content-range']).toBe(`bytes */${bytes.length}`);
    expect(await env.db.auditEvent.count({ where: { caseId: c.id, action: 'KEY_RELEASE' } })).toBe(
      releasesBefore,
    );
    expect(
      (await env.db.integrityCheck.findMany({ where: { evidenceId, trigger: 'ON_ACCESS' } })).map(
        (a) => a.result,
      ),
    ).toEqual(['PASS', 'PASS', 'PASS', 'PASS']);
  });

  it('resumes: HEAD reports what the server has; a wrong offset is refused', async () => {
    const c = await createCase();
    const bytes = randomBytes(10_000);
    const init = await call('meera.investigator', 'POST', `/cases/${c.id}/uploads`, {
      filename: 'a.pdf',
      mimeType: 'application/pdf',
      sizeBytes: bytes.length,
      sha256: sha(bytes),
    });
    const id = (init.json() as { id: string }).id;
    expect(
      (await tus('meera.investigator', 'PATCH', id, 0, bytes.subarray(0, 4000))).statusCode,
    ).toBe(204);
    const head = await tus('meera.investigator', 'HEAD', id);
    expect(head.statusCode).toBe(200);
    expect(head.headers['upload-offset']).toBe('4000');
    expect(head.headers['upload-length']).toBe('10000');
    expect(head.headers['tus-resumable']).toBe('1.0.0');
    const wrong = await tus('meera.investigator', 'PATCH', id, 0, bytes.subarray(0, 10));
    expect(wrong.statusCode).toBe(409);
    expect(wrong.json()).toMatchObject({ code: 'OFFSET_MISMATCH' });
    // Someone else's upload does not exist for them.
    expect((await tus('kavya.supervisor', 'HEAD', id)).statusCode).toBe(404);
    expect(
      (await tus('meera.investigator', 'PATCH', id, 4000, bytes.subarray(4000))).statusCode,
    ).toBe(204);
    await env.app.get(IngestService).idle();
    const s = (await call('meera.investigator', 'GET', `/uploads/${id}`)).json();
    expect(s).toMatchObject({ state: 'DONE', offset: 10000 });
    const ev = (await call('meera.investigator', 'GET', `/evidence/${s.evidenceId}`)).json();
    expect(ev).toMatchObject({ mediaType: 'DOCUMENT', title: 'a.pdf' });
  });

  it('rejects a file whose bytes do not match the declared SHA-256 and creates no evidence', async () => {
    const c = await createCase();
    const done = await upload('meera.investigator', c.id, randomBytes(5000), {
      sha256: 'a'.repeat(64),
    });
    expect(done).toMatchObject({ state: 'FAILED', failureCode: 'HASH_MISMATCH', evidenceId: null });
    expect(await env.db.evidence.count({ where: { caseId: c.id } })).toBe(0);
    const audit = await env.db.auditEvent.findFirst({
      where: { caseId: c.id, action: 'evidence.upload', result: 'DENY' },
    });
    expect(audit?.reason).toBe('HASH_MISMATCH');
  });

  it('refuses more bytes than declared, closed cases, oversize declarations and missing tus headers', async () => {
    const c = await createCase();
    const init = await call('meera.investigator', 'POST', `/cases/${c.id}/uploads`, {
      filename: 'x.bin',
      mimeType: 'application/octet-stream',
      sizeBytes: 10,
      sha256: sha(Buffer.alloc(10)),
    });
    const id = (init.json() as { id: string }).id;
    const over = await tus('meera.investigator', 'PATCH', id, 0, Buffer.alloc(20));
    expect(over.statusCode).toBe(413);
    const noTus = await env.app.inject({
      method: 'HEAD',
      url: api(`/uploads/tus/${id}`),
      headers: { authorization: `Bearer ${required(tokens['meera.investigator'], 't')}` },
    });
    expect(noTus.statusCode).toBe(412);

    const big = await call('meera.investigator', 'POST', `/cases/${c.id}/uploads`, {
      filename: 'huge.mp4',
      mimeType: 'video/mp4',
      sizeBytes: 10 * 1024 ** 4,
      sha256: 'b'.repeat(64),
    });
    expect(big.statusCode).toBe(413);

    await call('meera.investigator', 'PATCH', `/cases/${c.id}`, { status: 'CLOSED' });
    const closed = await call('meera.investigator', 'POST', `/cases/${c.id}/uploads`, {
      filename: 'a.txt',
      mimeType: 'text/plain',
      sizeBytes: 1,
      sha256: sha(Buffer.from('a')),
    });
    expect(closed.json()).toMatchObject({ code: 'CASE_CLOSED' });
  });

  it('handles an empty file', async () => {
    const c = await createCase();
    const done = await upload('meera.investigator', c.id, Buffer.alloc(0));
    expect(done).toMatchObject({ state: 'DONE' });
    const content = await call(
      'meera.investigator',
      'GET',
      `/evidence/${required(done.evidenceId, 'id')}/content`,
    );
    expect(content.statusCode).toBe(200);
    expect(content.rawPayload.length).toBe(0);
  });

  it('applies the policy: field officers see their own captures, outsiders see nothing', async () => {
    const c = await createCase();
    await call('meera.investigator', 'POST', `/cases/${c.id}/members`, {
      userId: await userId('ravi.officer'),
      caseRole: 'MEMBER',
    });
    const own = await upload('ravi.officer', c.id, randomBytes(2000));
    const theirs = await upload('meera.investigator', c.id, randomBytes(2000));
    const ownId = required(own.evidenceId, 'own');
    const theirsId = required(theirs.evidenceId, 'theirs');
    expect((await call('ravi.officer', 'GET', `/evidence/${ownId}/content`)).statusCode).toBe(200);
    const notOwn = await call('ravi.officer', 'GET', `/evidence/${theirsId}/content`);
    expect(notOwn.statusCode).toBe(403);
    expect(notOwn.json()).toMatchObject({ reason: 'NOT_OWN_CAPTURE' });
    expect((await call('ravi.officer', 'GET', `/evidence/${theirsId}`)).json()).toMatchObject({
      can: { viewContent: false },
    });
    expect((await call('meera.investigator', 'GET', `/evidence/${ownId}/content`)).statusCode).toBe(
      200,
    );
    expect((await call('arjun.analyst', 'GET', `/evidence/${ownId}`)).statusCode).toBe(403);
    expect((await call('arjun.analyst', 'GET', `/cases/${c.id}/evidence`)).statusCode).toBe(403);
    expect(
      (
        await call('arjun.analyst', 'POST', `/cases/${c.id}/uploads`, {
          filename: 'a',
          mimeType: 'text/plain',
          sizeBytes: 1,
          sha256: 'c'.repeat(64),
        })
      ).statusCode,
    ).toBe(403);

    const list = (
      await call('meera.investigator', 'GET', `/cases/${c.id}/evidence?limit=1`)
    ).json();
    expect(list.items).toHaveLength(1);
    expect(list.items[0].id).toBe(theirsId); // newest first
    const next = (
      await call(
        'meera.investigator',
        'GET',
        `/cases/${c.id}/evidence?limit=1&cursor=${list.nextCursor}`,
      )
    ).json();
    expect(next.items[0].id).toBe(ownId);
    expect(next.nextCursor).toBeNull();
    const q = (
      await call('meera.investigator', 'GET', `/cases/${c.id}/evidence?q=cctv&type=IMAGE`)
    ).json();
    expect(q.items).toHaveLength(2);
    const none = (
      await call('meera.investigator', 'GET', `/cases/${c.id}/evidence?type=VIDEO`)
    ).json();
    expect(none.items).toHaveLength(0);
  });
});

describe('integrity on read', () => {
  it('falls back to the replica when the primary is tampered, then blocks content when both are', async () => {
    const c = await createCase();
    const bytes = randomBytes(50_000);
    const id = required((await upload('meera.investigator', c.id, bytes)).evidenceId, 'id');
    const ev = (await call('meera.investigator', 'GET', `/evidence/${id}`)).json();

    primary().tamper(ev.storage[0].locator);
    const fromReplica = await call('meera.investigator', 'GET', `/evidence/${id}/content`);
    expect(fromReplica.statusCode).toBe(200);
    expect(fromReplica.headers['x-served-from']).toBe('S3');
    expect(sha(fromReplica.rawPayload)).toBe(sha(bytes));
    const after = (await call('meera.investigator', 'GET', `/evidence/${id}`)).json();
    expect(after.integrity).toBe('VERIFIED');
    expect(after.storage[0].state).toBe('CORRUPT');

    replica().tamper(ev.storage[1].locator);
    const blocked = await call('meera.investigator', 'GET', `/evidence/${id}/content`);
    expect(blocked.statusCode).toBe(409);
    expect(blocked.json()).toMatchObject({ code: 'INTEGRITY_MISMATCH' });
    const broken = (await call('meera.investigator', 'GET', `/evidence/${id}`)).json();
    expect(broken).toMatchObject({ integrity: 'MISMATCH', can: { viewContent: false } });

    // Blocked up front from now on, and an explicit verification records the failures.
    expect((await call('meera.investigator', 'GET', `/evidence/${id}/content`)).statusCode).toBe(
      409,
    );
    const v = await call('meera.investigator', 'POST', `/evidence/${id}/verify`);
    expect(v.statusCode, v.body).toBe(200);
    expect(v.json()).toMatchObject({ integrity: 'MISMATCH' });
    expect(v.json().checks.map((x: { result: string }) => x.result)).toEqual(['FAIL', 'FAIL']);
  });

  it('reports UNAVAILABLE (not MISMATCH) when storage cannot be reached', async () => {
    const c = await createCase();
    const id = required(
      (await upload('meera.investigator', c.id, randomBytes(1000))).evidenceId,
      'id',
    );
    primary().down = true;
    replica().down = true;
    try {
      const r = await call('meera.investigator', 'GET', `/evidence/${id}/content`);
      expect(r.statusCode).toBe(503);
      expect(r.json()).toMatchObject({ code: 'STORAGE_UNAVAILABLE' });
      expect((await call('meera.investigator', 'GET', `/evidence/${id}`)).json().integrity).toBe(
        'UNAVAILABLE',
      );
    } finally {
      primary().down = false;
      replica().down = false;
    }
    const v = (await call('meera.investigator', 'POST', `/evidence/${id}/verify`)).json();
    expect(v.integrity).toBe('VERIFIED');
  });

  it('keeps integrity checks append-only', async () => {
    const row = await env.db.integrityCheck.findFirstOrThrow();
    await expect(
      env.db.integrityCheck.update({ where: { id: row.id }, data: { result: 'FAIL' } }),
    ).rejects.toThrow(/append-only/);
    await expect(env.db.integrityCheck.delete({ where: { id: row.id } })).rejects.toThrow(
      /append-only/,
    );
  });

  it('fails an upload cleanly when a backend is down, without creating evidence', async () => {
    const c = await createCase();
    replica().down = true;
    try {
      const done = await upload('meera.investigator', c.id, randomBytes(1000));
      expect(done).toMatchObject({ state: 'FAILED', failureCode: 'STORAGE_UNAVAILABLE' });
    } finally {
      replica().down = false;
    }
    expect(await env.db.evidence.count({ where: { caseId: c.id } })).toBe(0);
  });
});

describe('ledger registration and custody (P1.3)', () => {
  const mock = () => env.app.get<MockLedger>(LedgerPort);
  type Timeline = {
    status: string;
    holderOrg: string;
    pending: { seq: number; toOrg: string } | null;
    events: Array<{ seq: number; type: string; actorOrg: string; ledgerTxId: string }>;
    queued: Array<{ state: string }>;
    can: Record<string, boolean>;
    approvals: Record<string, unknown>;
  };
  const timeline = async (who: string, id: string) => {
    const r = await call(who, 'GET', `/evidence/${id}/custody`);
    expect(r.statusCode, r.body).toBe(200);
    return r.json() as Timeline;
  };

  it('registers, transfers Police → FSL, and only the recipient can accept; history is ordered', async () => {
    const c = await createCase();
    const done = await upload('meera.investigator', c.id, randomBytes(2_000));
    const id = required(done.evidenceId, 'evidenceId');
    const t0 = await timeline('meera.investigator', id);
    expect(t0).toMatchObject({ status: 'IN_CUSTODY', holderOrg: 'POLICE', pending: null });
    expect(t0.events.map((e) => e.type)).toEqual(['REGISTERED']);
    expect(t0.can).toMatchObject({ initiateTransfer: true, accept: false });

    // FSL cannot see it before anything is sent their way.
    expect((await call('arjun.analyst', 'GET', `/evidence/${id}`)).statusCode).toBe(403);

    const arjun = await userId('arjun.analyst');
    // An investigator's cross-org transfer needs an approved request (P3.1).
    const unapproved = await call(
      'meera.investigator',
      'POST',
      `/evidence/${id}/custody/transfers`,
      {
        toOrg: 'FSL',
        reason: 'Send for image examination',
      },
    );
    expect(unapproved.statusCode).toBe(403);
    expect(unapproved.json()).toMatchObject({ code: 'APPROVAL_REQUIRED' });
    expect(t0.approvals).toMatchObject({ crossOrgTransfer: 'REQUIRED' });
    await approved('meera.investigator', id, 'TRANSFER', 'FSL');
    expect((await timeline('meera.investigator', id)).approvals).toMatchObject({
      crossOrgTransfer: 'APPROVED',
      transfers: [{ toOrg: 'FSL', state: 'APPROVED' }],
    });
    const tr = await call('meera.investigator', 'POST', `/evidence/${id}/custody/transfers`, {
      toOrg: 'FSL',
      toUserId: arjun,
      reason: 'Send for image examination',
    });
    expect(tr.statusCode, tr.body).toBe(200);
    expect(tr.json()).toMatchObject({
      outcome: 'COMMITTED',
      timeline: { status: 'TRANSFER_PENDING', pending: { seq: 2, toOrg: 'FSL' } },
    });
    expect((await env.db.approval.findFirstOrThrow({ where: { evidenceId: id } })).status).toBe(
      'EXECUTED',
    );

    // A second initiate while pending is refused by the ledger, not by guessing in the API.
    const again = await call('kavya.supervisor', 'POST', `/evidence/${id}/custody/transfers`, {
      toOrg: 'FSL',
      reason: 'Duplicate click',
    });
    expect(again.statusCode, again.body).toBe(409);
    expect(again.json()).toMatchObject({
      code: 'LEDGER_REFUSED',
      detail: expect.stringMatching(/^BAD_STATE/),
    });

    // The named recipient now sees it; the investigator cannot accept on FSL's behalf.
    expect((await call('arjun.analyst', 'GET', `/evidence/${id}`)).statusCode).toBe(200);
    const wrong = await call(
      'meera.investigator',
      'POST',
      `/evidence/${id}/custody/transfers/2/accept`,
      {},
    );
    expect(wrong.statusCode).toBe(403);
    const stale = await call(
      'arjun.analyst',
      'POST',
      `/evidence/${id}/custody/transfers/1/accept`,
      {},
    );
    expect(stale.statusCode, stale.body).toBe(409);
    expect(stale.json()).toMatchObject({ code: 'LEDGER_REFUSED' });

    const acc = await call(
      'arjun.analyst',
      'POST',
      `/evidence/${id}/custody/transfers/2/accept`,
      {},
    );
    expect(acc.statusCode, acc.body).toBe(200);
    const t1 = (acc.json() as { timeline: Timeline }).timeline;
    expect(t1).toMatchObject({ status: 'IN_CUSTODY', holderOrg: 'FSL', pending: null });
    expect(t1.events.map((e) => [e.seq, e.type, e.actorOrg])).toEqual([
      [1, 'REGISTERED', 'POLICE'],
      [2, 'TRANSFER_INITIATED', 'POLICE'],
      [3, 'TRANSFER_ACCEPTED', 'FSL'],
    ]);
    expect(new Set(t1.events.map((e) => e.ledgerTxId)).size).toBe(3);
    const row = await env.db.evidence.findUniqueOrThrow({ where: { id } });
    expect(row).toMatchObject({
      currentHolderOrg: 'FSL',
      currentHolderUserId: arjun,
      custodySeq: 3,
    });
  });

  it('keeps a step queued (not applied) while the ledger is down, then commits it exactly once', async () => {
    const c = await createCase();
    const done = await upload('meera.investigator', c.id, randomBytes(1_000));
    const id = required(done.evidenceId, 'evidenceId');
    await approved('meera.investigator', id, 'TRANSFER', 'FSL');
    mock().down = true;
    try {
      const tr = await call('meera.investigator', 'POST', `/evidence/${id}/custody/transfers`, {
        toOrg: 'FSL',
        reason: 'Send for examination',
      });
      expect(tr.statusCode, tr.body).toBe(200);
      expect(tr.json()).toMatchObject({
        outcome: 'QUEUED',
        timeline: { status: 'IN_CUSTODY', pending: null, queued: [{ state: 'PENDING' }] },
      });
      const busy = await call('kavya.supervisor', 'POST', `/evidence/${id}/custody/transfers`, {
        toOrg: 'COURT',
        reason: 'Another',
      });
      expect(busy.json()).toMatchObject({ code: 'LEDGER_BUSY' });
    } finally {
      mock().down = false;
    }
    await env.db.ledgerOutbox.updateMany({
      where: { evidenceId: id },
      data: { nextAttemptAt: new Date() },
    });
    await env.app.get(LedgerService).drain();
    const t = await timeline('meera.investigator', id);
    expect(t).toMatchObject({ status: 'TRANSFER_PENDING', queued: [] });
    expect(t.events.map((e) => e.type)).toEqual(['REGISTERED', 'TRANSFER_INITIATED']);
  });

  it('records a holder’s manual verification on the ledger', async () => {
    const c = await createCase();
    const done = await upload('meera.investigator', c.id, randomBytes(1_000));
    const id = required(done.evidenceId, 'evidenceId');
    expect((await call('meera.investigator', 'POST', `/evidence/${id}/verify`)).statusCode).toBe(
      200,
    );
    await env.app.get(LedgerService).drain();
    const t = await timeline('meera.investigator', id);
    expect(t.events.map((e) => e.type)).toEqual(['REGISTERED', 'INTEGRITY_VERIFIED']);
  });
});

/** Requests an approval as `who` and has kavya (or `approvers`) approve it; returns the approval id. */
async function approved(
  who: string,
  evidenceId: string,
  kind: string,
  toOrg?: string,
  approvers = ['kavya.supervisor'],
) {
  const r = await call(who, 'POST', '/approvals', {
    kind,
    evidenceId,
    ...(toOrg ? { toOrg } : {}),
    reason: 'Needed for the investigation',
  });
  expect(r.statusCode, r.body).toBe(201);
  const id = (r.json() as { approval: { id: string } }).approval.id;
  for (const a of approvers) {
    const d = await call(a, 'POST', `/approvals/${id}/decide`, { decision: 'APPROVE' });
    expect(d.statusCode, d.body).toBe(200);
  }
  return id;
}

describe('approvals, legal hold and disposition (P3.1)', () => {
  type Result = { approval: { id: string; status: string; approvedCount: number; can: object } };

  it('the chaincode itself refuses an unapproved cross-org transfer', async () => {
    const c = await createCase();
    const id = required(
      (await upload('meera.investigator', c.id, randomBytes(500))).evidenceId,
      'id',
    );
    await expect(
      env.app.get<MockLedger>(LedgerPort).submit(
        'POLICE',
        'InitiateTransfer',
        JSON.stringify({
          idempotencyKey: randomUUID(),
          actor: { userId: await userId('meera.investigator'), role: 'INVESTIGATOR' },
          evidenceId: id,
          toOrg: 'FSL',
          reason: 'bypassing the API',
        }),
      ),
    ).rejects.toMatchObject({ code: 'APPROVAL_REQUIRED' });
  });

  it('a requester can never approve their own request; a rejection needs a note', async () => {
    const c = await createCase();
    const id = required(
      (await upload('meera.investigator', c.id, randomBytes(500))).evidenceId,
      'id',
    );
    const r = await call('meera.investigator', 'POST', '/approvals', {
      kind: 'TRANSFER',
      evidenceId: id,
      toOrg: 'FSL',
      reason: 'Send for examination',
    });
    expect(r.statusCode, r.body).toBe(201);
    const ap = (r.json() as Result).approval;
    expect(ap).toMatchObject({ status: 'PENDING', can: { decide: false, cancel: true } });
    const self = await call('meera.investigator', 'POST', `/approvals/${ap.id}/decide`, {
      decision: 'APPROVE',
    });
    expect(self.statusCode).toBe(403);
    const pending = (await call('kavya.supervisor', 'GET', '/approvals?view=pending')).json() as {
      items: Array<{ id: string; can: { decide: boolean } }>;
    };
    expect(pending.items.find((i) => i.id === ap.id)?.can.decide).toBe(true);
    const noNote = await call('kavya.supervisor', 'POST', `/approvals/${ap.id}/decide`, {
      decision: 'REJECT',
    });
    expect(noNote.statusCode).toBe(400);
    const rej = await call('kavya.supervisor', 'POST', `/approvals/${ap.id}/decide`, {
      decision: 'REJECT',
      note: 'Not yet',
    });
    expect((rej.json() as Result).approval.status).toBe('REJECTED');
    const dup = await call('meera.investigator', 'POST', '/approvals', {
      kind: 'SEALED_ACCESS',
      evidenceId: id,
      reason: 'Not sealed at all',
    });
    expect(dup.json()).toMatchObject({ code: 'NOT_NEEDED' });

    // Supervisors themselves can be the requester; then they cannot decide either.
    const hold = await call('kavya.supervisor', 'POST', `/evidence/${id}/custody/legal-hold`, {
      reason: 'Court order 12/2026',
    });
    expect(hold.statusCode, hold.body).toBe(200);
    const rel = await call('kavya.supervisor', 'POST', '/approvals', {
      kind: 'LEGAL_HOLD_RELEASE',
      evidenceId: id,
      reason: 'Order lifted',
    });
    const relId = (rel.json() as Result).approval.id;
    const selfSup = await call('kavya.supervisor', 'POST', `/approvals/${relId}/decide`, {
      decision: 'APPROVE',
    });
    expect(selfSup.statusCode).toBe(403);
    expect(selfSup.json()).toMatchObject({ reason: 'SELF_APPROVAL_FORBIDDEN' });
  });

  it('a legal hold blocks disposition; disposition needs two approvers and shreds the keys', async () => {
    const c = await createCase();
    const id = required(
      (await upload('meera.investigator', c.id, randomBytes(800))).evidenceId,
      'id',
    );
    const hold = await call('kavya.supervisor', 'POST', `/evidence/${id}/custody/legal-hold`, {
      reason: 'Court order 12/2026',
    });
    expect(hold.statusCode, hold.body).toBe(200);
    expect((hold.json() as { timeline: { legalHold: boolean } }).timeline.legalHold).toBe(true);

    // Under hold: no disposition request, no disposition.
    const req = await call('meera.investigator', 'POST', '/approvals', {
      kind: 'DISPOSITION',
      evidenceId: id,
      reason: 'Case closed',
    });
    expect(req.json()).toMatchObject({
      code: 'LEDGER_REFUSED',
      detail: expect.stringMatching(/^LEGAL_HOLD/),
    });
    const direct = await call('kavya.supervisor', 'POST', `/evidence/${id}/custody/dispose`, {
      reason: 'Case closed',
    });
    expect(direct.statusCode).toBe(403);
    expect(direct.json()).toMatchObject({ code: 'APPROVAL_REQUIRED' });

    // Releasing the hold needs another supervisor.
    const noApproval = await call(
      'kavya.supervisor',
      'POST',
      `/evidence/${id}/custody/legal-hold/release`,
      { reason: 'Order lifted' },
    );
    expect(noApproval.json()).toMatchObject({ code: 'APPROVAL_REQUIRED' });
    await approved('kavya.supervisor', id, 'LEGAL_HOLD_RELEASE', undefined, ['rohan.supervisor']);
    const released = await call(
      'kavya.supervisor',
      'POST',
      `/evidence/${id}/custody/legal-hold/release`,
      { reason: 'Order lifted' },
    );
    expect(released.statusCode, released.body).toBe(200);

    // Two-person rule.
    const d = await call('meera.investigator', 'POST', '/approvals', {
      kind: 'DISPOSITION',
      evidenceId: id,
      reason: 'Case closed, retention period over',
    });
    const dId = (d.json() as Result).approval.id;
    const one = await call('kavya.supervisor', 'POST', `/approvals/${dId}/decide`, {
      decision: 'APPROVE',
    });
    expect((one.json() as Result).approval).toMatchObject({ status: 'PENDING', approvedCount: 1 });
    const twice = await call('kavya.supervisor', 'POST', `/approvals/${dId}/decide`, {
      decision: 'APPROVE',
    });
    expect(twice.json()).toMatchObject({ code: 'NOT_DECIDABLE' });
    const early = await call('meera.investigator', 'POST', `/evidence/${id}/custody/dispose`, {
      reason: 'Case closed',
    });
    expect(early.json()).toMatchObject({ code: 'APPROVAL_REQUIRED' });
    const two = await call('rohan.supervisor', 'POST', `/approvals/${dId}/decide`, {
      decision: 'APPROVE',
    });
    expect((two.json() as Result).approval.status).toBe('APPROVED');

    const gone = await call('meera.investigator', 'POST', `/evidence/${id}/custody/dispose`, {
      reason: 'Case closed',
    });
    expect(gone.statusCode, gone.body).toBe(200);
    expect((gone.json() as { timeline: { status: string } }).timeline.status).toBe('DISPOSED');
    const so = await env.db.storageObject.findMany({ where: { evidenceId: id } });
    expect(so.length).toBeGreaterThan(0);
    expect(so.every((s) => s.dekWrapped === 'SHREDDED')).toBe(true);
    const content = await call('meera.investigator', 'GET', `/evidence/${id}/content`);
    expect(content.statusCode).toBe(410);
  });

  it('opens sealed content only under the caller’s own approved request', async () => {
    const c = await createCase();
    const bytes = randomBytes(600);
    const init = await call('meera.investigator', 'POST', `/cases/${c.id}/uploads`, {
      filename: 'statement.pdf',
      mimeType: 'application/pdf',
      sizeBytes: bytes.length,
      sha256: sha(bytes),
      title: 'Sealed statement',
      sensitivity: 'SEALED',
    });
    expect(init.statusCode, init.body).toBe(201);
    const s = init.json() as { id: string };
    expect((await tus('meera.investigator', 'PATCH', s.id, 0, bytes)).statusCode).toBe(204);
    await env.app.get(IngestService).idle();
    await env.app.get(LedgerService).drain();
    const id = required(
      (
        (await call('meera.investigator', 'GET', `/uploads/${s.id}`)).json() as {
          evidenceId: string | null;
        }
      ).evidenceId,
      'id',
    );
    const blocked = await call('meera.investigator', 'GET', `/evidence/${id}/content`);
    expect(blocked.statusCode).toBe(403);
    expect(blocked.json()).toMatchObject({ code: 'APPROVAL_REQUIRED' });
    await approved('meera.investigator', id, 'SEALED_ACCESS');
    const opened = await call('meera.investigator', 'GET', `/evidence/${id}/content`);
    expect(opened.statusCode).toBe(200);
    // Sealed previews carry the viewer's watermark (server time); the bytes themselves stay exact.
    expect(sha(opened.rawPayload)).toBe(sha(bytes));
    const mark = decodeURIComponent(String(opened.headers['x-lv-watermark']));
    const viewer = await env.db.user.findUniqueOrThrow({
      where: { username: 'meera.investigator' },
    });
    expect(mark).toContain(viewer.name);
    expect(mark).toContain('meera.investigator');
    expect(mark).toMatch(/\d{4}-\d{2}-\d{2} \d{2}:\d{2} UTC/);
    expect(mark).toContain(String(opened.headers['x-request-id']));
  });

  it('normal items carry no watermark', async () => {
    const c = await createCase();
    const done = await upload('meera.investigator', c.id, randomBytes(100));
    const r = await call(
      'meera.investigator',
      'GET',
      `/evidence/${required(done.evidenceId, 'id')}/content`,
    );
    expect(r.statusCode).toBe(200);
    expect(r.headers['x-lv-watermark']).toBeUndefined();
  });
});

describe('approval policies (spec §11.4)', () => {
  type Policy = {
    kind: string;
    requiredApprovers: number;
    ttlHours: number;
    minimumApprovers: number;
  };

  it('only the system admin changes them; supervisors read them; others are refused', async () => {
    for (const who of ['meera.investigator', 'arjun.analyst'])
      expect((await call(who, 'GET', '/approval-policies')).statusCode, who).toBe(403);
    const list = await call('kavya.supervisor', 'GET', '/approval-policies');
    expect(list.statusCode, list.body).toBe(200);
    const items = (list.json() as { items: Policy[] }).items;
    expect(items.find((p) => p.kind === 'DISPOSITION')).toMatchObject({
      requiredApprovers: 2,
      ttlHours: 72,
      minimumApprovers: 2,
    });
    expect(items).toHaveLength(5);
    const body = { requiredApprovers: 2, ttlHours: 24, reason: 'Two-person rule for transfers' };
    expect(
      (await call('kavya.supervisor', 'PATCH', '/approval-policies/TRANSFER', body)).statusCode,
    ).toBe(403);
    const below = await call('suresh.admin', 'PATCH', '/approval-policies/DISPOSITION', {
      ...body,
      requiredApprovers: 1,
    });
    expect(below.statusCode).toBe(422);
    expect(below.json()).toMatchObject({ code: 'BELOW_MINIMUM' });
    for (const bad of [
      { ...body, requiredApprovers: 6 },
      { ...body, ttlHours: 73 },
      { ...body, reason: '' },
    ])
      expect(
        (await call('suresh.admin', 'PATCH', '/approval-policies/TRANSFER', bad)).statusCode,
      ).toBe(400);
  });

  it('a stricter policy applies to new requests on the ledger; open requests keep their values', async () => {
    const c = await createCase();
    const id = required(
      (await upload('meera.investigator', c.id, randomBytes(500))).evidenceId,
      'id',
    );
    const before = await call('meera.investigator', 'POST', '/approvals', {
      kind: 'TRANSFER',
      evidenceId: id,
      toOrg: 'FSL',
      reason: 'Send for examination',
    });
    expect(before.statusCode, before.body).toBe(201);
    const old = (before.json() as { approval: { id: string; required: number } }).approval;
    expect(old.required).toBe(1);

    const r = await call('suresh.admin', 'PATCH', '/approval-policies/TRANSFER', {
      requiredApprovers: 2,
      ttlHours: 24,
      reason: 'Two-person rule for transfers',
    });
    expect(r.statusCode, r.body).toBe(200);
    expect(r.json()).toMatchObject({
      requiredApprovers: 2,
      ttlHours: 24,
      updatedBy: { username: 'suresh.admin' },
    });
    const audit = await env.db.auditEvent.findFirst({ where: { action: 'approvalPolicy.update' } });
    expect(audit?.reason).toContain('TRANSFER: approvers 1→2, ttl 72h→24h');

    try {
      // The open request is unchanged: one approval still approves it.
      const d = await call('kavya.supervisor', 'POST', `/approvals/${old.id}/decide`, {
        decision: 'APPROVE',
      });
      expect((d.json() as { approval: { status: string } }).approval.status).toBe('APPROVED');

      const c2 = await createCase();
      const id2 = required(
        (await upload('meera.investigator', c2.id, randomBytes(500))).evidenceId,
        'id',
      );
      const n = await call('meera.investigator', 'POST', '/approvals', {
        kind: 'TRANSFER',
        evidenceId: id2,
        toOrg: 'FSL',
        reason: 'Send for examination',
      });
      expect(n.statusCode, n.body).toBe(201);
      const a = (
        n.json() as {
          approval: { id: string; required: number; createdAt: string; expiresAt: string };
        }
      ).approval;
      expect(a.required).toBe(2);
      expect(Date.parse(a.expiresAt) - Date.parse(a.createdAt)).toBe(24 * 3600_000);
      const one = await call('kavya.supervisor', 'POST', `/approvals/${a.id}/decide`, {
        decision: 'APPROVE',
      });
      expect((one.json() as { approval: { status: string } }).approval.status).toBe('PENDING');
      const two = await call('rohan.supervisor', 'POST', `/approvals/${a.id}/decide`, {
        decision: 'APPROVE',
      });
      expect((two.json() as { approval: { status: string } }).approval.status).toBe('APPROVED');
    } finally {
      await call('suresh.admin', 'PATCH', '/approval-policies/TRANSFER', {
        requiredApprovers: 1,
        ttlHours: 72,
        reason: 'Back to the default',
      });
    }
  });

  it('the table itself refuses values below the chaincode floor', async () => {
    await expect(
      env.db.approvalPolicy.update({
        where: { kind: 'DISPOSITION' },
        data: { requiredApprovers: 1 },
      }),
    ).rejects.toThrow();
    await expect(
      env.db.approvalPolicy.update({ where: { kind: 'TRANSFER' }, data: { ttlHours: 100 } }),
    ).rejects.toThrow();
  });
});

function randomUuid() {
  return '01890000-0000-7000-8000-000000000000';
}

describe('content-type check at ingest (security checklist)', () => {
  it('records whether the bytes match the declared type, and keeps a mislabelled file as received', async () => {
    const c = await createCase();
    const jpeg = Buffer.concat([
      Buffer.from([0xff, 0xd8, 0xff, 0xe0]),
      Buffer.from('jpeg body for the check'),
    ]);
    const ok = await upload('meera.investigator', c.id, jpeg);
    expect(ok.state).toBe('DONE');
    const a = (await call('meera.investigator', 'GET', `/evidence/${ok.evidenceId}`)).json();
    expect(a.metadata.contentType).toEqual({ detected: 'image/jpeg', agrees: true });

    // PNG bytes declared as image/jpeg: still evidence (sealed, registered, original kept), flagged as a mismatch.
    const png = Buffer.concat([
      Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
      Buffer.from('png body for the check'),
    ]);
    const bad = await upload('meera.investigator', c.id, png);
    expect(bad.state).toBe('DONE');
    const b = (await call('meera.investigator', 'GET', `/evidence/${bad.evidenceId}`)).json();
    expect(b.mimeType).toBe('image/jpeg');
    expect(b.sha256).toBe(sha(png));
    expect(b.metadata.contentType).toEqual({ detected: 'image/png', agrees: false });

    // Plain text has no signature: unknown, not a mismatch.
    const txt = await upload('meera.investigator', c.id, Buffer.from('just some words'));
    const t = (await call('meera.investigator', 'GET', `/evidence/${txt.evidenceId}`)).json();
    expect(t.metadata.contentType).toEqual({ detected: null, agrees: null });
  });
});
