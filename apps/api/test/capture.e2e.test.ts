// Signed phone captures (P2.1/P2.2): enrolment, a device-signed manifest, idempotent re-declares, tamper rejection,
// and recovery after the server fails an upload for a retryable reason (the phone's sync queue retries it).
import canonicalize from 'canonicalize';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import {
  createHash,
  createPublicKey,
  generateKeyPairSync,
  randomBytes,
  randomUUID,
  sign,
  type KeyObject,
} from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { CaptureService } from '../src/modules/capture/capture.service';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import type { MemoryStore } from '../src/modules/storage/memory';
import { REPLICA_STORE } from '../src/modules/storage/ports';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
const api = (path: string) => `/api/v1${path}`;
const sha = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');

async function call(
  who: string,
  method: 'GET' | 'POST' | 'DELETE',
  path: string,
  payload?: unknown,
) {
  return env.app.inject({
    method,
    url: api(path),
    headers: {
      authorization: `Bearer ${required(tokens[who], `token for ${who}`)}`,
      'x-client': 'mobile',
      ...(method === 'POST' ? { 'idempotency-key': randomUUID() } : {}),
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

const settle = async () => {
  await env.app.get(IngestService).idle();
  await env.app.get(LedgerService).drain();
};

let deviceId = '';
let privateKey: KeyObject;
let caseId = '';
let meeraId = '';

function captureBody(bytes: Buffer, over: Record<string, unknown> = {}) {
  const captureId = randomUUID();
  const manifest = {
    v: 1,
    captureId,
    deviceId,
    userId: meeraId,
    caseId,
    taskId: null,
    file: {
      sha256: sha(bytes),
      sizeBytes: bytes.length,
      mimeType: 'image/jpeg',
      originalName: 'IMG_1.jpg',
    },
    capturedAt: { value: new Date(Date.now() - 300_000).toISOString(), source: 'DEVICE' },
    deviceClockOffsetSec: 0,
    location: { source: 'NONE' },
    captureMode: 'PHOTO',
    notes: null,
    missingFields: ['location'],
    appVersion: 'test',
    ...over,
  };
  const manifestSignature = sign(
    'sha256',
    Buffer.from(canonicalize(manifest) ?? ''),
    privateKey,
  ).toString('base64');
  return { captureId, deviceId, manifest, manifestSignature, caseId };
}

const jpeg = (n: number) => Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0]), randomBytes(n)]);

beforeAll(async () => {
  env = await startEnv();
  for (const u of ['meera.investigator', 'kavya.supervisor'])
    tokens[u] = (await signIn(env, u)).accessToken;
  meeraId = (await env.db.user.findUniqueOrThrow({ where: { username: 'meera.investigator' } })).id;

  const code = await call('kavya.supervisor', 'POST', '/devices/enroll-code', { userId: meeraId });
  expect(code.statusCode, code.body).toBe(201);
  const keys = generateKeyPairSync('ec', { namedCurve: 'P-256' });
  privateKey = keys.privateKey;
  const reg = await call('meera.investigator', 'POST', '/devices/register', {
    enrollCode: code.json().code,
    platform: 'DEV',
    model: 'test software key',
    publicKeyPem: keys.publicKey.export({ type: 'spki', format: 'pem' }).toString(),
    attestationChain: [],
    securityLevel: 'SOFTWARE',
  });
  expect(reg.statusCode, reg.body).toBe(201);
  deviceId = reg.json().id;
  await settle();

  const c = await call('meera.investigator', 'POST', '/cases', {
    title: 'Capture test',
    policeStation: 'Test PS',
    offenceSections: ['BNS 303(2)'],
  });
  expect(c.statusCode, c.body).toBe(201);
  caseId = c.json().id;
}, 300_000);
afterAll(async () => env?.stop());

describe('signed phone captures', () => {
  it('seals a signed capture once, however often it is declared again', async () => {
    const bytes = jpeg(4000);
    const body = captureBody(bytes);
    const first = await call('meera.investigator', 'POST', '/captures', body);
    expect(first.statusCode, first.body).toBe(201);
    const upId = first.json().upload.id as string;
    for (let i = 0; i < 3; i++) {
      const again = await call('meera.investigator', 'POST', '/captures', body);
      expect(again.statusCode).toBe(200);
      expect(again.json().upload.id).toBe(upId);
    }
    // Resume after a partial send: HEAD says where to continue.
    expect(
      (await tus('meera.investigator', 'PATCH', upId, 0, bytes.subarray(0, 1500))).statusCode,
    ).toBe(204);
    const head = await tus('meera.investigator', 'HEAD', upId);
    expect(head.headers['upload-offset']).toBe('1500');
    const stale = await tus('meera.investigator', 'PATCH', upId, 0, bytes);
    expect(stale.statusCode).toBe(409);
    expect(stale.json().code).toBe('OFFSET_MISMATCH');
    expect(
      (await tus('meera.investigator', 'PATCH', upId, 1500, bytes.subarray(1500))).statusCode,
    ).toBe(204);
    await settle();

    const st = (
      await call('meera.investigator', 'GET', `/captures/${body.captureId}/status`)
    ).json();
    expect(st.upload.state).toBe('DONE');
    const ev = (await call('meera.investigator', 'GET', `/evidence/${st.evidenceId}`)).json();
    expect(ev).toMatchObject({ sha256: sha(bytes), source: 'DEVICE_SIGNED' });
    expect(await env.db.evidence.count({ where: { caseId, sha256: sha(bytes) } })).toBe(1);
  });

  it('refuses a manifest changed after signing, and a reused capture id with other details', async () => {
    const bytes = jpeg(100);
    const body = captureBody(bytes);
    const tampered = { ...body, manifest: { ...body.manifest, notes: 'edited after signing' } };
    const t = await call('meera.investigator', 'POST', '/captures', tampered);
    expect(t.statusCode).toBe(422);
    expect(t.json().code).toBe('SIGNATURE_INVALID');

    expect((await call('meera.investigator', 'POST', '/captures', body)).statusCode).toBe(201);
    const other = captureBody(bytes, { captureId: body.captureId, notes: 'different' });
    const conflict = await call('meera.investigator', 'POST', '/captures', {
      ...other,
      captureId: body.captureId,
    });
    expect(conflict.statusCode).toBe(409);
    expect(conflict.json().code).toBe('CAPTURE_CONFLICT');
  });

  it('recovers when storage fails after every byte arrived: the retry reopens the same upload', async () => {
    const bytes = jpeg(3000);
    const body = captureBody(bytes);
    const first = await call('meera.investigator', 'POST', '/captures', body);
    const upId = first.json().upload.id as string;
    const replica = env.app.get<MemoryStore>(REPLICA_STORE);
    replica.down = true;
    try {
      expect((await tus('meera.investigator', 'PATCH', upId, 0, bytes)).statusCode).toBe(204);
      await settle();
    } finally {
      replica.down = false;
    }
    const failed = (
      await call('meera.investigator', 'GET', `/captures/${body.captureId}/status`)
    ).json();
    expect(failed.upload).toMatchObject({ state: 'FAILED', failureCode: 'STORAGE_UNAVAILABLE' });
    expect(failed.evidenceId ?? null).toBeNull();

    // The phone's queue treats STORAGE_UNAVAILABLE as retryable: it declares again and resends.
    const again = await call('meera.investigator', 'POST', '/captures', body);
    expect(again.statusCode).toBe(200);
    expect(again.json().upload).toMatchObject({ id: upId, state: 'RECEIVING' });
    expect((await tus('meera.investigator', 'HEAD', upId)).headers['upload-offset']).toBe('0');
    expect((await tus('meera.investigator', 'PATCH', upId, 0, bytes)).statusCode).toBe(204);
    await settle();

    const st = (
      await call('meera.investigator', 'GET', `/captures/${body.captureId}/status`)
    ).json();
    expect(st.upload.state).toBe('DONE');
    expect(await env.db.evidence.count({ where: { caseId, sha256: sha(bytes) } })).toBe(1);
  });

  it('refuses captures from a revoked device', async () => {
    const rev = await call(
      'kavya.supervisor',
      'DELETE',
      `/devices/${deviceId}?reason=${encodeURIComponent('Phone reported lost')}`,
    );
    expect(rev.statusCode, rev.body).toBe(200);
    await settle();
    const r = await call('meera.investigator', 'POST', '/captures', captureBody(jpeg(10)));
    expect(r.statusCode).toBe(403);
    expect(r.json().code).toBe('DEVICE_NOT_TRUSTED');
  });
});

describe('Android Key Attestation at enrolment', () => {
  // A real chain from Google's keyattestation test data (factory key, Google RSA root): see fixtures README.
  const pems = (f: string) =>
    readFileSync(join(__dirname, 'fixtures/attestation', f), 'utf8').match(
      /-----BEGIN CERTIFICATE-----[\s\S]+?-----END CERTIFICATE-----/g,
    ) ?? [];
  const real = pems('akita_sdk34_TEE_EC_NONE.pem');
  const leafKey = createPublicKey(real[0] as string)
    .export({ type: 'spki', format: 'pem' })
    .toString();
  const enrol = async (chain: string[]) => {
    const code = await call('kavya.supervisor', 'POST', '/devices/enroll-code', {
      userId: meeraId,
    });
    expect(code.statusCode, code.body).toBe(201);
    return call('meera.investigator', 'POST', '/devices/register', {
      enrollCode: code.json().code,
      platform: 'ANDROID',
      model: 'attestation test',
      publicKeyPem: leafKey,
      attestationChain: chain,
      securityLevel: 'TEE',
    });
  };

  it('records a chain that ends in Google’s root as ROOT_VERIFIED, on the device and on the ledger', async () => {
    const r = await enrol(real);
    expect(r.statusCode, r.body).toBe(201);
    expect(r.json()).toMatchObject({ attestationState: 'ROOT_VERIFIED' });
    expect(r.json().attestationNote).toContain('Google RSA root');
    // Revocation is not consulted in tests (no network): said so, never "not revoked".
    expect(r.json().attestationNote).toContain('revocation was not checked');
    await settle();
    const out = await env.db.ledgerOutbox.findFirstOrThrow({
      where: { fn: 'RegisterDevice', payload: { path: ['id'], equals: r.json().id } },
    });
    expect((out.payload as { attestationSummary: string }).attestationSummary).toMatch(
      /^ANDROID TEE: .*Google RSA root/,
    );
  });

  it('refuses a forged chain and audits the refusal', async () => {
    const other = pems('frankel_sdk37_TEE_EC_2026.pem');
    const before = await env.db.auditEvent.count({
      where: { action: 'device.register', result: 'DENY' },
    });
    const r = await enrol([real[0] as string, ...other.slice(1)]);
    expect(r.statusCode).toBe(422);
    expect(r.json()).toMatchObject({ code: 'KEY_INVALID', title: 'Attestation chain is broken' });
    expect(
      await env.db.auditEvent.count({ where: { action: 'device.register', result: 'DENY' } }),
    ).toBe(before + 1);
  });

  it('judges devices enrolled before the roots were pinned, once', async () => {
    const r = await enrol(real);
    expect(r.statusCode, r.body).toBe(201);
    await env.db.device.update({
      where: { id: r.json().id },
      data: { attestationState: null, attestationNote: 'old note' },
    });
    const svc = env.app.get(CaptureService);
    const first = await svc.recheckAttestations();
    expect(first.checked).toBeGreaterThanOrEqual(1);
    expect(first.refused).toBe(0);
    expect(await env.db.device.findUniqueOrThrow({ where: { id: r.json().id } })).toMatchObject({
      attestationState: 'ROOT_VERIFIED',
    });
    expect(await svc.recheckAttestations()).toEqual({ checked: 0, refused: 0 });
  });

  it('a consistent chain without a Google root is kept as UNKNOWN_ROOT outside production', async () => {
    const r = await enrol(real.slice(0, -2));
    // Without its last two certificates the chain still links but no pinned root signed its top.
    expect(r.statusCode, r.body).toBe(201);
    expect(r.json().attestationState).toBe('UNKNOWN_ROOT');
  });
});
