// `make capture-check` (dev only, spec §24 P2.1 acceptance): enrol a software P-256 test device, send a signed capture,
// then show that a tampered manifest is rejected, revocation blocks captures and the TSA token verifies.
// Prints ids, statuses and timings only: never passwords, TOTP secrets, tokens or keys.
import canonicalize from 'canonicalize';
import { createHash, generateKeyPairSync, randomBytes, randomUUID, sign } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sha = (b: Uint8Array | string) => createHash('sha256').update(b).digest('hex');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
let failures = 0;

type Json = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any

function check(ok: boolean, text: string) {
  console.log(`  ${ok ? '✓' : '✗'} ${text}`);
  if (!ok) failures++;
}

async function call(
  method: string,
  path: string,
  token?: string,
  body?: unknown,
  extra: Record<string, string> = {},
) {
  const res = await fetch(BASE + path, {
    method,
    headers: {
      'x-client': 'mobile',
      ...(body !== undefined ? { 'content-type': 'application/json' } : {}),
      ...(token ? { authorization: `Bearer ${token}` } : {}),
      ...extra,
    },
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  let json: Json = {};
  try {
    json = (await res.json()) as Json;
  } catch {
    /* empty */
  }
  return { status: res.status, json };
}

async function signIn(username: string): Promise<{ token: string; id: string }> {
  const line = seedOut.split('\n').find((l) => l.includes(username) && l.includes('TOTP secret:'));
  const secret = line?.split('TOTP secret:')[1]?.trim().split(' ')[0];
  if (!secret || !password)
    throw new Error(`no seeded credentials for ${username} (run make seed)`);
  const login = await call('POST', '/auth/login', undefined, { username, password });
  for (let i = 0; i < 3; i++) {
    const v = await call('POST', '/auth/mfa/verify', undefined, {
      mfaToken: login.json['mfaToken'],
      code: await generate({ secret }),
    });
    if (v.status === 200) return { token: v.json['accessToken'], id: v.json['user'].id };
    await sleep(31_000 - (Date.now() % 30_000));
  }
  throw new Error(`sign-in failed for ${username}`);
}

async function main() {
  console.log('LawVault P2.1 secure-capture check (dev stack, software test key)');
  const kavya = await signIn('kavya.supervisor');
  const meera = await signIn('meera.investigator');

  console.log('\n▸ Enrol a device');
  const code = await call('POST', '/devices/enroll-code', kavya.token, { userId: meera.id });
  check(code.status === 201, `supervisor issued a one-time enrolment code (${code.status})`);
  const denied = await call('POST', '/devices/enroll-code', meera.token, { userId: meera.id });
  check(denied.status === 403, `an investigator cannot issue codes (${denied.status})`);
  const { publicKey, privateKey } = generateKeyPairSync('ec', { namedCurve: 'P-256' });
  const reg = await call('POST', '/devices/register', meera.token, {
    enrollCode: code.json['code'],
    platform: 'DEV',
    model: 'capture-check software key',
    publicKeyPem: publicKey.export({ type: 'spki', format: 'pem' }).toString(),
    attestationChain: [],
    securityLevel: 'SOFTWARE',
  });
  check(
    reg.status === 201 && reg.json['status'] === 'ACTIVE',
    `device ${String(reg.json['id'])} is ${String(reg.json['status'])} (ledger tx ${String(reg.json['registeredTxId']).slice(0, 12)}…)`,
  );
  const reuse = await call('POST', '/devices/register', meera.token, {
    ...reg.json,
    enrollCode: code.json['code'],
    publicKeyPem: publicKey.export({ type: 'spki', format: 'pem' }).toString(),
    attestationChain: [],
    securityLevel: 'SOFTWARE',
    platform: 'DEV',
    model: 'x',
  });
  check(
    reuse.status === 422,
    `the code cannot be used twice (${reuse.status} ${String(reuse.json['code'])})`,
  );
  const deviceId = String(reg.json['id']);

  const c = await call(
    'POST',
    '/cases',
    meera.token,
    {
      title: 'P2.1 capture check',
      policeStation: 'VV Puram PS, Mysuru',
      offenceSections: ['BNS 303(2)'],
    },
    { 'idempotency-key': randomUUID() },
  );
  const caseId = String(c.json['id']);

  const bytes = new Uint8Array([
    ...new TextEncoder().encode(`capture ${new Date().toISOString()}\n`),
    ...randomBytes(64 * 1024),
  ]);
  const manifestFor = (captureId: string, body: Uint8Array) => ({
    v: 1 as const,
    captureId,
    deviceId,
    userId: meera.id,
    caseId,
    taskId: null,
    file: {
      sha256: sha(body),
      sizeBytes: body.length,
      mimeType: 'image/jpeg',
      originalName: 'IMG_0001.jpg',
    },
    capturedAt: { value: new Date().toISOString(), source: 'DEVICE' as const },
    deviceClockOffsetSec: 0,
    location: { lat: 12.3052, lon: 76.6552, accuracyM: 8, source: 'GPS' as const, fixAgeSec: 3 },
    captureMode: 'PHOTO' as const,
    notes: null,
    missingFields: [],
    appVersion: 'capture-check',
  });
  const signManifest = (m: object) =>
    sign('sha256', Buffer.from(canonicalize(m) ?? ''), privateKey).toString('base64');

  console.log('\n▸ Signed capture');
  const captureId = randomUUID();
  const manifest = manifestFor(captureId, bytes);
  const sig = signManifest(manifest);
  const body = { captureId, deviceId, manifest, manifestSignature: sig, caseId };
  const cap = await call('POST', '/captures', meera.token, body);
  check(
    cap.status === 201,
    `capture declared (${cap.status}); manifest ${String(cap.json['manifestSha256']).slice(0, 12)}…`,
  );
  const replay = await call('POST', '/captures', meera.token, body);
  check(
    replay.status === 200 && replay.json['upload']?.id === cap.json['upload']?.id,
    `replay is idempotent (${replay.status}, same upload)`,
  );

  console.log('\n▸ Tampered manifest');
  const tampered = { ...body, captureId: randomUUID() };
  tampered.manifest = {
    ...manifest,
    captureId: tampered.captureId,
    capturedAt: { value: '2020-01-01T00:00:00.000Z', source: 'DEVICE' },
  };
  const t = await call('POST', '/captures', meera.token, tampered);
  check(
    t.status === 422 && t.json['code'] === 'SIGNATURE_INVALID',
    `changed capture time after signing → ${t.status} ${String(t.json['code'])}`,
  );
  const conflict = await call('POST', '/captures', meera.token, {
    ...body,
    manifest: { ...manifest, notes: 'edited' },
    manifestSignature: signManifest({ ...manifest, notes: 'edited' }),
  });
  check(
    conflict.status === 409,
    `same capture id, different manifest → ${conflict.status} ${String(conflict.json['code'])}`,
  );

  console.log('\n▸ Interrupted sync: 10 re-declares, resumed partial uploads (P2.2)');
  const url = API + String(cap.json['upload']['uploadUrl']);
  const tus = { authorization: `Bearer ${meera.token}`, 'tus-resumable': '1.0.0' };
  const piece = Math.ceil(bytes.length / 10);
  const uploadIds = new Set<string>();
  for (let i = 0; i < 10; i++) {
    const again = await call('POST', '/captures', meera.token, body);
    uploadIds.add(String(again.json['upload']?.id));
    const head = await fetch(url, { method: 'HEAD', headers: tus });
    const offset = Number(head.headers.get('upload-offset'));
    if (offset >= bytes.length) break;
    await fetch(url, {
      method: 'PATCH',
      headers: {
        ...tus,
        'content-type': 'application/offset+octet-stream',
        'upload-offset': String(offset),
      },
      body: bytes.subarray(offset, Math.min(bytes.length, offset + piece)),
    });
  }
  check(uploadIds.size === 1, `10 re-declares reuse one upload (${uploadIds.size} distinct)`);

  console.log('\n▸ Upload, seal, timestamp, register');
  let st: Json = {};
  for (let i = 0; i < 60; i++) {
    st = (await call('GET', `/captures/${captureId}/status`, meera.token)).json;
    if (st['onLedger'] || st['upload']?.state === 'FAILED') break;
    await sleep(500);
  }
  check(
    st['onLedger'] === true,
    `${String(st['evidenceCode'])} registered on the ledger (upload ${String(st['upload']?.state)})`,
  );
  check(
    st['tsa']?.verified === true,
    `RFC 3161 token from "${String(st['tsa']?.tsaName)}" at ${String(st['tsa']?.genTime)}`,
  );
  const ev = await call('GET', `/evidence/${String(st['evidenceId'])}`, meera.token);
  check(ev.json['source'] === 'DEVICE_SIGNED', `evidence source ${String(ev.json['source'])}`);
  const tsa = await call('GET', `/evidence/${String(st['evidenceId'])}/tsa`, meera.token);
  check(
    tsa.json['verified'] === true,
    `TSA token re-verified against the TSA CA (${String(tsa.json['verified'])})`,
  );

  console.log('\n▸ Revocation');
  const rev = await call(
    'DELETE',
    `/devices/${deviceId}?reason=${encodeURIComponent('Phone reported lost')}`,
    kavya.token,
  );
  check(
    rev.status === 200 && rev.json['status'] === 'REVOKED',
    `supervisor revoked the device (${rev.status})`,
  );
  const id2 = randomUUID();
  const m2 = manifestFor(id2, bytes);
  const after = await call('POST', '/captures', meera.token, {
    captureId: id2,
    deviceId,
    manifest: m2,
    manifestSignature: signManifest(m2),
    caseId,
  });
  check(
    after.status === 403 && after.json['code'] === 'DEVICE_NOT_TRUSTED',
    `capture from the revoked device → ${after.status} ${String(after.json['code'])}`,
  );

  console.log(
    `\n${failures === 0 ? '✓ P2.1 checks passed' : `✗ ${failures} check(s) failed`}  (evidence ${String(st['evidenceCode'])}: make tsa-verify EV=${String(st['evidenceCode'])})`,
  );
  if (failures) process.exitCode = 1;
}

main().catch((e: unknown) => {
  console.error(e instanceof Error ? e.message : e);
  process.exitCode = 1;
});
