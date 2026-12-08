// E10 resilience evaluation on the running stack (`make eval-E10`, spec §22): outage, missing object and corrupt
// replica injected as separate conditions; for each we measure the detection delay of an on-demand scan, check
// that the state reported is the right one (and only that one), recover through the two-person flow, and check the
// recovered copy's hash. Writes docs/evaluation/E10-resilience.json and .md.
import { execFileSync } from 'node:child_process';
import { createHash, randomBytes } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const sha = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');
const COMPOSE = [
  'compose',
  '-f',
  'infra/docker-compose.yml',
  '--env-file',
  'infra/.env',
  '--profile',
  'core',
];
let failures = 0;

type Json = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any

function check(ok: boolean, text: string) {
  console.log(`  ${ok ? '✓' : '✗'} ${text}`);
  if (!ok) failures++;
  return ok;
}

async function call(method: string, path: string, token?: string, body?: unknown) {
  const res = await fetch(BASE + path, {
    method,
    headers: {
      ...(body !== undefined ? { 'content-type': 'application/json' } : {}),
      ...(token ? { authorization: `Bearer ${token}` } : {}),
      ...(method === 'POST' ? { 'idempotency-key': crypto.randomUUID() } : {}),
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

async function signIn(username: string): Promise<string> {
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
    if (v.status === 200) return v.json['accessToken'] as string;
    await sleep(31_000 - (Date.now() % 30_000));
  }
  throw new Error(`sign-in failed for ${username}`);
}

async function upload(token: string, caseId: string, i: number) {
  const bytes = randomBytes(64 * 1024);
  const init = await call('POST', `/cases/${caseId}/uploads`, token, {
    filename: `e10-${i}.jpg`,
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: `e10-${i}.jpg`,
  });
  await fetch(API + String(init.json['uploadUrl']), {
    method: 'PATCH',
    headers: {
      authorization: `Bearer ${token}`,
      'tus-resumable': '1.0.0',
      'content-type': 'application/offset+octet-stream',
      'upload-offset': '0',
    },
    body: bytes,
  });
  for (let k = 0; k < 120; k++) {
    const u = await call('GET', `/uploads/${String(init.json['id'])}`, token);
    if (u.json['evidenceId']) {
      const ev = await call('GET', `/evidence/${String(u.json['evidenceId'])}`, token);
      return { id: String(u.json['evidenceId']), code: String(ev.json['code']) };
    }
    await sleep(500);
  }
  throw new Error('upload not finalized');
}

const docker = (...args: string[]) =>
  execFileSync('docker', [...COMPOSE, ...args], { stdio: ['ignore', 'pipe', 'pipe'] }).toString();

async function main() {
  const meera = await signIn('meera.investigator');
  const admin = await signIn('suresh.admin');
  const supervisor = await signIn('kavya.supervisor');
  const c = await call('POST', '/cases', meera, {
    title: 'E10 resilience',
    policeStation: 'Mandi PS',
    offenceSections: ['BNS 303(2)'],
  });
  const caseId = String(c.json['id']);
  const items = [];
  for (let i = 0; i < 3; i++) items.push(await upload(meera, caseId, i));
  console.log(`case ${String(c.json['code'])}: ${items.map((x) => x.code).join(', ')}`);
  const [i0, i1, i2] = items;
  if (!i0 || !i1 || !i2) throw new Error('uploads failed');

  const scan = async (kind: 'AVAILABILITY' | 'INTEGRITY') => {
    const r = await call('POST', '/admin/resilience/scan', admin, { kind });
    if (r.status !== 200) throw new Error(`scan ${kind}: ${r.status}`);
    return r.json;
  };
  const problemsFor = async (evidenceId: string) =>
    ((await call('GET', '/admin/resilience', admin)).json['problems'] as Json[]).filter(
      (p) => p['evidenceId'] === evidenceId,
    );
  await scan('INTEGRITY');
  const results: Json[] = [];

  // ---- outage
  console.log('\noutage (IPFS nodes stopped)');
  const t0 = Date.now();
  docker('stop', 'ipfs0', 'ipfs1');
  const tInjected = Date.now();
  const s1 = await scan('AVAILABILITY');
  const tDetected = Date.now();
  const p1 = await problemsFor(i0.id);
  const ok1 = check(
    p1.length === 1 && p1[0]?.['state'] === 'UNAVAILABLE' && p1[0]?.['backend'] === 'IPFS',
    `IPFS copy reported UNAVAILABLE (not MISSING, not CORRUPT); scan saw ${String(s1['unavailable'])} unavailable`,
  );
  const notRecoverable = await call('POST', '/admin/resilience/recoveries', admin, {
    storageObjectId: p1[0]?.['id'],
    reason: 'E10 outage',
  });
  check(notRecoverable.json['code'] === 'NOT_RECOVERABLE', 'an outage is not offered for recovery');
  docker('start', 'ipfs0', 'ipfs1');
  let cleared = false;
  for (let i = 0; i < 30 && !cleared; i++) {
    await sleep(2000);
    await scan('AVAILABILITY');
    cleared = (await problemsFor(i0.id)).length === 0;
  }
  const tCleared = Date.now();
  check(cleared, 'copies are HEALTHY again once the nodes are back (no recovery needed)');
  results.push({
    condition: 'outage',
    injectedState: 'UNAVAILABLE',
    detectedCorrectly: ok1,
    detectionDelayMs: tDetected - tInjected,
    injectMs: tInjected - t0,
    recovery: 'not needed: backend returned',
    clearedAfterMs: tCleared - tDetected,
  });

  // ---- missing and corrupt
  for (const [condition, item, state] of [
    ['missing', i1, 'MISSING'],
    ['corrupt', i2, 'CORRUPT'],
  ] as const) {
    console.log(`\n${condition} (S3 replica of ${item.code})`);
    docker('exec', '-T', 'api', 'node', 'dist/scripts/sim-storage.js', condition, item.code);
    const tIn = Date.now();
    const av = await scan('AVAILABILITY');
    const afterAvail = await problemsFor(item.id);
    let tDet = Date.now();
    let scanUsed = 'availability';
    if (condition === 'corrupt') {
      check(afterAvail.length === 0, 'an availability probe alone does not see corruption');
      await scan('INTEGRITY');
      tDet = Date.now();
      scanUsed = 'integrity';
    } else void av;
    const p = await problemsFor(item.id);
    const okState = check(
      p.length === 1 && p[0]?.['state'] === state && p[0]?.['backend'] === 'S3',
      `S3 copy reported ${state} only`,
    );
    const req = await call('POST', '/admin/resilience/recoveries', admin, {
      storageObjectId: p[0]?.['id'],
      reason: `E10 ${condition} replica`,
    });
    check(req.status === 201, `recovery requested by an admin (HTTP ${req.status})`);
    const self = await call(
      'POST',
      `/admin/resilience/recoveries/${String(req.json['id'])}/approve`,
      admin,
      {},
    );
    check(self.status === 403, 'the requester (admin) cannot approve it');
    const tRec = Date.now();
    const ap = await call(
      'POST',
      `/admin/resilience/recoveries/${String(req.json['id'])}/approve`,
      supervisor,
      { note: 'E10' },
    );
    const tDone = Date.now();
    const okRec = check(
      ap.status === 200 && ap.json['status'] === 'EXECUTED',
      `recovery approved by a supervisor and executed (${String(ap.json['status'] ?? ap.json['code'])})`,
    );
    await scan('INTEGRITY');
    const clean = (await problemsFor(item.id)).length === 0;
    check(clean, 'integrity scan after recovery: all live copies HEALTHY');
    const ev = await call('GET', `/evidence/${item.id}/custody`, meera);
    const events = (ev.json['items'] ?? ev.json['events'] ?? []) as Json[];
    const onLedger = events.some((e) => e['type'] === 'RECOVERED_FROM_REPLICA');
    check(onLedger, 'RECOVERED_FROM_REPLICA is in the custody timeline (ledger)');
    results.push({
      condition,
      injectedState: state,
      scanUsed,
      detectedCorrectly: okState,
      detectionDelayMs: tDet - tIn,
      recovery: okRec ? 'EXECUTED' : 'FAILED',
      recoveryMs: tDone - tRec,
      recoveredHashMatches: !!ap.json['recoveredSha256'] && clean,
      ledgerRecorded: onLedger,
    });
  }

  const dash = (await call('GET', '/admin/resilience', admin)).json;
  const out = {
    experiment: 'E10 resilience',
    ranAt: new Date().toISOString(),
    stack: 'make up (2 Kubo nodes + IPFS Cluster primary, MinIO replica), on-demand scans',
    copiesScanned: dash['lastIntegrityScan']?.['objects'] ?? null,
    intervals: dash['intervals'],
    results,
  };
  mkdirSync('docs/evaluation', { recursive: true });
  writeFileSync('docs/evaluation/E10-resilience.json', `${JSON.stringify(out, null, 2)}\n`);
  const rows = results
    .map(
      (r) =>
        `| ${String(r['condition'])} | ${String(r['injectedState'])} | ${r['detectedCorrectly'] ? 'yes' : 'NO'} | ${String(r['detectionDelayMs'])} | ${String(r['recovery'])} | ${r['recoveredHashMatches'] === undefined ? '—' : r['recoveredHashMatches'] ? 'yes' : 'NO'} |`,
    )
    .join('\n');
  writeFileSync(
    'docs/evaluation/E10-resilience.md',
    `# E10 Resilience (generated by \`make eval-E10\`)

Run ${out.ranAt} on the local stack. Each condition is injected on its own and detected by an **on-demand** scan
(\`POST /admin/resilience/scan\`); ${String(out.copiesScanned)} live copies were in the last integrity scan.

| Condition | Expected state | Detected as expected | Detection delay (ms) | Recovery | Recovered hash matches |
|---|---|---|---|---|---|
${rows}

- Detection delay here is injection → end of the on-demand scan that reported it. With the scheduler alone the
  worst case adds the scan interval: availability every ${String(out.intervals?.['availabilitySeconds'])} s,
  integrity every ${String(out.intervals?.['integritySeconds'])} s (corruption is only visible to integrity scans).
- Recovery needs a supervisor other than the requester; the restored copy is read back and its ciphertext SHA-256
  compared with the recorded one before anything is marked healthy, then \`RECOVERED_FROM_REPLICA\` goes on the ledger.
- A corrupt S3 object is quarantined as found (new object key for the restored copy; the locked version stays).
- Limits: one machine, small files (64 KiB), S3 faults only for missing/corrupt, IPFS for the outage; not a
  measurement of production scale.
`,
  );
  console.log('\nwrote docs/evaluation/E10-resilience.{json,md}');
  if (failures) {
    console.error(`\n${failures} check(s) failed`);
    process.exit(1);
  }
  console.log('\nE10: all checks passed');
}

main().catch((e: unknown) => {
  console.error(String((e as Error).message).split('\n')[0]);
  // Never leave the IPFS nodes stopped.
  try {
    execFileSync('docker', [...COMPOSE, 'start', 'ipfs0', 'ipfs1'], { stdio: 'ignore' });
  } catch {
    /* empty */
  }
  process.exit(1);
});
