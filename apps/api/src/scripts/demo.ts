// `make demo` (dev only, spec §24 P1.8): the Phase-1 story end to end against the running stack —
// register → transfer → retrieve → verify → QR verify → unauthorized denied → tamper detected.
// Prints ids, statuses and timings only: never passwords, TOTP secrets or tokens.
import { execFileSync } from 'node:child_process';
import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const env = readFileSync('infra/.env', 'utf8');
const password = /^SEED_PASSWORD=(.*)$/m.exec(env)?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sha = (b: Uint8Array) => createHash('sha256').update(b).digest('hex');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const started = Date.now();
let failures = 0;

type Json = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any

function step(title: string) {
  console.log(`\n▸ ${title}  (+${((Date.now() - started) / 1000).toFixed(1)} s)`);
}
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
  const buf = new Uint8Array(await res.arrayBuffer());
  let json: Json = {};
  try {
    json = JSON.parse(new TextDecoder().decode(buf)) as Json;
  } catch {
    /* binary body */
  }
  return { status: res.status, json, buf };
}

async function signIn(username: string): Promise<{ token: string; id: string }> {
  const line = seedOut.split('\n').find((l) => l.includes(username) && l.includes('TOTP secret:'));
  const secret = line?.split('TOTP secret:')[1]?.trim().split(' ')[0];
  if (!secret || !password)
    throw new Error(`demo: no seeded credentials for ${username} (run make seed)`);
  const login = await call('POST', '/auth/login', undefined, { username, password });
  for (let i = 0; i < 3; i++) {
    const v = await call('POST', '/auth/mfa/verify', undefined, {
      mfaToken: login.json['mfaToken'],
      code: await generate({ secret }),
    });
    if (v.status === 200) return { token: v.json['accessToken'], id: v.json['user'].id };
    await sleep(31_000 - (Date.now() % 30_000)); // a TOTP code is accepted once; wait for the next one
  }
  throw new Error(`demo: sign-in failed for ${username}`);
}

async function until<T>(f: () => Promise<T>, ok: (v: T) => boolean, ms = 30_000): Promise<T> {
  const end = Date.now() + ms;
  for (;;) {
    const v = await f();
    if (ok(v) || Date.now() > end) return v;
    await sleep(500);
  }
}

async function main() {
  console.log('LawVault Phase-1 demo (dev stack, seeded personas)');
  step('Sign in: investigator (Police), analyst (FSL), legal reviewer (Court)');
  const meera = await signIn('meera.investigator');
  const arjun = await signIn('arjun.analyst');
  const priya = await signIn('priya.court');
  check(true, 'three personas signed in with password + TOTP');
  const ls = await call('GET', '/ledger/status', meera.token);
  check(
    ls.json['state'] === 'CONNECTED',
    `ledger ${String(ls.json['mode'])} · ${String(ls.json['channel'])}: ${String(ls.json['state'])}`,
  );

  step('Register: create a case and upload evidence (hash → tus → seal → ledger)');
  const c = await call(
    'POST',
    '/cases',
    meera.token,
    {
      title: 'Demo: hit-and-run, Mysuru ring road',
      policeStation: 'VV Puram PS, Mysuru',
      firNumber: `DEMO-${new Date().toISOString().slice(0, 10)}`,
      offenceSections: ['BNS 106(2)', 'BNS 281'],
    },
    { 'idempotency-key': randomUUID() },
  );
  check(c.status === 201, `case ${c.json['code']} created`);
  const bytes = new Uint8Array([
    ...new TextEncoder().encode(`Dashcam export ${new Date().toISOString()}\n`),
    ...randomBytes(256 * 1024),
  ]);
  const digest = sha(bytes);
  const up = await call(
    'POST',
    `/cases/${c.json['id']}/uploads`,
    meera.token,
    {
      filename: 'dashcam-0412.mp4',
      mimeType: 'video/mp4',
      sizeBytes: bytes.length,
      sha256: digest,
      title: 'Dashcam clip, ring road junction',
    },
    { 'idempotency-key': randomUUID() },
  );
  await fetch(API + String(up.json['uploadUrl']), {
    method: 'PATCH',
    headers: {
      authorization: `Bearer ${meera.token}`,
      'tus-resumable': '1.0.0',
      'content-type': 'application/offset+octet-stream',
      'upload-offset': '0',
    },
    body: bytes,
  });
  const done = await until(
    () => call('GET', `/uploads/${up.json['id']}`, meera.token),
    (r) => ['DONE', 'FAILED'].includes(r.json['state']),
  );
  check(
    done.json['state'] === 'DONE',
    `sealed: encrypted on IPFS + S3 and read back (${String(done.json['state'])})`,
  );
  const evId = String(done.json['evidenceId']);
  const ev = await until(
    () => call('GET', `/evidence/${evId}`, meera.token),
    (r) => r.json['onLedger'] === true,
  );
  check(
    ev.json['onLedger'] === true && ev.json['sha256'] === digest,
    `${ev.json['code']} registered on the ledger with the client's SHA-256`,
  );
  const code = String(ev.json['code']);

  step('Approval: two-person rule for cross-org transfers (spec §11.4 demo config)');
  const admin = await signIn('suresh.admin');
  const policy = await call('PATCH', '/approval-policies/TRANSFER', admin.token, {
    requiredApprovers: 2,
    ttlHours: 72,
    reason: 'Demo config (spec §11.4): cross-org transfers need two supervisors',
  });
  check(policy.status === 200, `TRANSFER needs 2 approvers, set by the admin (${policy.status})`);
  const kavya = await signIn('kavya.supervisor');
  const rohan = await signIn('rohan.supervisor');
  const req = await call('POST', '/approvals', meera.token, {
    kind: 'TRANSFER',
    evidenceId: evId,
    toOrg: 'FSL',
    reason: 'Send to FSL for video examination',
  });
  const apId = String(req.json['approval']?.id);
  const self = await call('POST', `/approvals/${apId}/decide`, meera.token, {
    decision: 'APPROVE',
  });
  check(self.status === 403, `the requester cannot approve their own request (${self.status})`);
  check(
    req.json['approval']?.required === 2,
    `the ledger records 2 required approvers (${String(req.json['approval']?.required)})`,
  );
  const first = await call('POST', `/approvals/${apId}/decide`, kavya.token, {
    decision: 'APPROVE',
  });
  check(
    first.json['approval']?.status === 'PENDING',
    `one supervisor's approval keeps it pending (${String(first.json['approval']?.status)})`,
  );
  const twice = await call('POST', `/approvals/${apId}/decide`, kavya.token, {
    decision: 'APPROVE',
  });
  check(twice.status >= 400, `the same supervisor cannot count twice (${twice.status})`);
  const ok = await call('POST', `/approvals/${apId}/decide`, rohan.token, { decision: 'APPROVE' });
  check(
    ok.json['approval']?.status === 'APPROVED',
    `approved by a second supervisor, recorded on the ledger (${String(ok.json['approval']?.status)})`,
  );

  step('Transfer: Police → FSL, accepted by the analyst');
  const tr = await call('POST', `/evidence/${evId}/custody/transfers`, meera.token, {
    toOrg: 'FSL',
    toUserId: arjun.id,
    reason: 'Send to FSL for video examination',
  });
  const seq = tr.json['timeline']?.pending?.seq;
  check(
    tr.status === 200 && seq !== undefined,
    `transfer initiated (${String(tr.json['outcome'])})`,
  );
  const wrong = await call(
    'POST',
    `/evidence/${evId}/custody/transfers/${seq}/accept`,
    priya.token,
    {},
  );
  check(wrong.status === 403, `Court cannot accept a transfer addressed to FSL (${wrong.status})`);
  const acc = await call(
    'POST',
    `/evidence/${evId}/custody/transfers/${seq}/accept`,
    arjun.token,
    {},
  );
  check(
    acc.status === 200 && acc.json['timeline']?.holderOrg === 'FSL',
    `FSL accepted; holder is now ${String(acc.json['timeline']?.holderOrg)}`,
  );

  step('Retrieve and verify: FSL downloads and re-checks both stored copies');
  const content = await call('GET', `/evidence/${evId}/content`, arjun.token);
  check(
    content.status === 200 && sha(content.buf) === digest,
    'downloaded bytes hash to the registered fingerprint',
  );
  const ver = await call('POST', `/evidence/${evId}/verify`, arjun.token);
  check(
    ver.json['integrity'] === 'VERIFIED',
    `integrity ${String(ver.json['integrity'])} (${(ver.json['checks'] ?? []).map((x: Json) => `${x.backend} ${x.result}`).join(', ')})`,
  );

  step('Unauthorized access is denied');
  const denied = await call('GET', `/evidence/${evId}/content`, priya.token);
  check(
    denied.status === 403 || denied.status === 404,
    `Court reviewer without a share cannot open the content (${denied.status})`,
  );
  const anon = await call('GET', `/evidence/${evId}`);
  check(anon.status === 401, `no session → ${anon.status}`);

  step('QR verify: an outsider checks a copy without signing in');
  const qr = await call('POST', `/evidence/${evId}/qr`, arjun.token);
  const pub = await call('GET', `/public/verify/${String(qr.json['token'])}`);
  check(
    pub.json['ledger']?.state === 'CONFIRMED',
    `portal facts: ${String(pub.json['code'])}, ledger ${String(pub.json['ledger']?.state)}, ${String(pub.json['custodyEventCount'])} custody events`,
  );
  check(pub.json['sha256'] === digest, 'original file → Match ✓');
  const altered = Uint8Array.from(bytes);
  altered[0] = (altered[0] ?? 0) ^ 1;
  check(sha(altered) !== pub.json['sha256'], 'one byte changed → Mismatch ✗');
  console.log(`  portal link: ${String(qr.json['url']).slice(0, 60)}…`);

  step('Tamper: flip a byte in both stored copies, then re-verify');
  execFileSync(
    'docker',
    [
      'compose',
      '-f',
      'infra/docker-compose.yml',
      '--env-file',
      'infra/.env',
      'exec',
      '-T',
      'api',
      'node',
      'dist/scripts/sim-tamper.js',
      code,
    ],
    { stdio: 'ignore' },
  );
  const ver2 = await call('POST', `/evidence/${evId}/verify`, arjun.token);
  check(
    ver2.json['integrity'] === 'MISMATCH',
    `integrity ${String(ver2.json['integrity'])} — tampering detected`,
  );
  const blocked = await call('GET', `/evidence/${evId}/content`, arjun.token);
  check(
    blocked.status === 409,
    `content blocked (${blocked.status} ${String(blocked.json['code'])})`,
  );
  const pub2 = await call('GET', `/public/verify/${String(qr.json['token'])}`);
  check(
    pub2.json['ledger']?.state === 'CONFIRMED' && pub2.json['integrity'] === 'MISMATCH',
    'ledger still holds the original fingerprint; portal shows the stored-copy mismatch',
  );
  const tl = await call('GET', `/evidence/${evId}/custody`, arjun.token);
  check(
    Array.isArray(tl.json['events']),
    `custody history intact: ${(tl.json['events'] ?? []).map((e: Json) => e.type).join(' → ')}`,
  );

  const secs = (Date.now() - started) / 1000;
  console.log(
    `\n${failures === 0 ? '✓ Demo complete' : `✗ ${failures} check(s) failed`} in ${secs.toFixed(1)} s (target < 600 s).`,
  );
  if (failures) process.exitCode = 1;
}

main().catch((e: unknown) => {
  console.error(e instanceof Error ? e.message : e);
  process.exitCode = 1;
});
