// E7 offline sync on the running stack (`make eval-E7`, spec §22.1): the phone's sync protocol under the faults the
// field app meets. A software test device is enrolled and N synthetic captures are signed "offline" (capture time
// minutes before they are sent), then each is synced by a client that behaves like the mobile queue worker:
// declare (idempotent), HEAD the tus upload, PATCH from the server's offset, poll until on the ledger, at most 10
// attempts. Faults per capture, from a seeded plan:
//   lost-declare     the declare response never arrives; the client declares again
//   killed-upload    the app dies mid-PATCH (the request body breaks off); the next run resumes from HEAD
//   stale-offset     the client PATCHes from an offset it remembered wrongly; 409, then it asks HEAD
//   replay-10        after success, the whole queue runs 10 more times (the app re-sends on every start)
// Metrics: success rate, duplicates (evidence rows beyond one per capture; must be 0), uploads per capture (must be
// 1), hash consistency (registered SHA-256, re-downloaded content and the storage check all equal the phone's).
// This covers the protocol. Airplane mode and killing the real app are a manual step on a phone (see the report).
// Writes docs/evaluation/E7-offline-sync.{json,md}. Prints ids, codes, counts and timings only.
import canonicalize from 'canonicalize';
import { createHash, generateKeyPairSync, randomUUID, sign } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sha = (b: Uint8Array | string) => createHash('sha256').update(b).digest('hex');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const N = Number(process.env['E7_N'] ?? 12);
const SEED = Number(process.env['E7_SEED'] ?? 7);
const MAX_ATTEMPTS = 10;

type Json = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any
type Fault = 'none' | 'lost-declare' | 'killed-upload' | 'stale-offset' | 'replay-10';
const FAULTS: Fault[] = ['none', 'lost-declare', 'killed-upload', 'stale-offset', 'replay-10'];

/** mulberry32: a small seeded generator, so a run can be repeated exactly. */
function rng(seed: number) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

let rateWaits = 0;
async function call(
  method: string,
  path: string,
  token?: string,
  body?: unknown,
  extra: Record<string, string> = {},
): Promise<{ status: number; json: Json }> {
  for (;;) {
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
    if (res.status === 429) {
      rateWaits++;
      await sleep(1000 * Number(res.headers.get('retry-after') ?? 5));
      continue;
    }
    let json: Json = {};
    try {
      json = (await res.json()) as Json;
    } catch {
      /* empty */
    }
    return { status: res.status, json };
  }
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

type Outcome = {
  n: number;
  fault: Fault;
  captureId: string;
  attempts: number;
  declares: number;
  patches: number;
  offsetConflicts: number;
  lockWaits: number;
  killedRequests: number;
  uploadIds: number;
  onLedger: boolean;
  evidenceId: string | null;
  evidenceCode: string | null;
  syncMs: number;
  /** Uploads the server failed after receiving every byte (e.g. STORAGE_UNAVAILABLE), recovered by the retry. */
  serverFailures: string[];
  lastFailure: string | null;
};

async function main() {
  console.log(`LawVault E7 offline sync (protocol level, ${N} synthetic captures, seed ${SEED})`);
  const random = rng(SEED);
  const kavya = await signIn('kavya.supervisor');
  const meera = await signIn('meera.investigator');

  const code = await call('POST', '/devices/enroll-code', kavya.token, { userId: meera.id });
  const { publicKey, privateKey } = generateKeyPairSync('ec', { namedCurve: 'P-256' });
  const reg = await call('POST', '/devices/register', meera.token, {
    enrollCode: code.json['code'],
    platform: 'DEV',
    model: 'eval-e7 software key',
    publicKeyPem: publicKey.export({ type: 'spki', format: 'pem' }).toString(),
    attestationChain: [],
    securityLevel: 'SOFTWARE',
  });
  if (reg.status !== 201)
    throw new Error(`device enrolment failed (${reg.status} ${reg.json['code']})`);
  const deviceId = String(reg.json['id']);
  const c = await call(
    'POST',
    '/cases',
    meera.token,
    {
      title: 'E7 offline sync (synthetic)',
      policeStation: 'Evaluation',
      offenceSections: ['BNS 303(2)'],
    },
    { 'idempotency-key': randomUUID() },
  );
  const caseId = String(c.json['id']);
  console.log(`  device ${deviceId.slice(0, 8)}…, case ${String(c.json['code'])}`);

  // Captured "offline": signed on the phone minutes before the network is back.
  const items = Array.from({ length: N }, (_, n) => {
    const bytes = new Uint8Array(32 * 1024 + Math.floor(random() * 96 * 1024));
    for (let i = 0; i < bytes.length; i++) bytes[i] = Math.floor(random() * 256);
    bytes.set([0xff, 0xd8, 0xff, 0xe0]); // JPEG signature, matching the declared type
    const captureId = randomUUID();
    const manifest = {
      v: 1 as const,
      captureId,
      deviceId,
      userId: meera.id,
      caseId,
      taskId: null,
      file: {
        sha256: sha(bytes),
        sizeBytes: bytes.length,
        mimeType: 'image/jpeg',
        originalName: `IMG_E7_${String(n + 1).padStart(3, '0')}.jpg`,
      },
      capturedAt: {
        value: new Date(Date.now() - (N - n) * 60_000).toISOString(),
        source: 'DEVICE' as const,
      },
      deviceClockOffsetSec: 0,
      location: { source: 'NONE' as const }, // no fix indoors: recorded as missing, never guessed
      captureMode: 'PHOTO' as const,
      notes: null,
      missingFields: ['location'],
      appVersion: 'eval-e7',
    };
    const manifestSignature = sign(
      'sha256',
      Buffer.from(canonicalize(manifest) ?? ''),
      privateKey,
    ).toString('base64');
    return {
      n,
      bytes,
      fault: FAULTS[n % FAULTS.length] ?? 'none',
      body: { captureId, deviceId, manifest, manifestSignature, caseId },
    };
  });

  const outcomes: Outcome[] = [];
  for (const it of items) {
    const o: Outcome = {
      n: it.n,
      fault: it.fault,
      captureId: it.body.captureId,
      attempts: 0,
      declares: 0,
      patches: 0,
      offsetConflicts: 0,
      lockWaits: 0,
      killedRequests: 0,
      uploadIds: 0,
      onLedger: false,
      evidenceId: null,
      evidenceCode: null,
      syncMs: 0,
      serverFailures: [],
      lastFailure: null,
    };
    const uploads = new Set<string>();
    const t0 = Date.now();
    const size = it.bytes.length;
    let st: Json = {};
    // One pass = one run of the phone's sync engine for this item: declare (reopens an upload the server
    // failed for a retryable reason), send from the server's offset, wait for the seal. A retryable failure
    // backs off like the phone (2^attempts s, capped here at 8 s) and the next pass starts again.
    while (st['onLedger'] !== true && o.attempts < MAX_ATTEMPTS) {
      o.attempts++;
      if (o.attempts > 1 && o.lastFailure) await sleep(1000 * Math.min(8, 2 ** (o.attempts - 1)));
      const d = await call('POST', '/captures', meera.token, it.body);
      o.declares++;
      if (d.status !== 200 && d.status !== 201) {
        o.lastFailure = String(d.json['code']);
        if (o.attempts === 1)
          console.log(
            `    declare refused: ${d.status} ${String(d.json['code'])} ${String(d.json['detail'] ?? '')}`,
          );
        continue;
      }
      if (it.fault === 'lost-declare' && o.attempts === 1) continue; // the response never reached the phone
      uploads.add(String(d.json['upload']?.id));
      const url = API + String(d.json['upload']?.uploadUrl);
      const tus = { authorization: `Bearer ${meera.token}`, 'tus-resumable': '1.0.0' };
      const head = await fetch(url, { method: 'HEAD', headers: tus });
      let offset = Number(head.headers.get('upload-offset'));
      const complete = head.status === 404 || head.status === 409 || offset >= size;
      const patch = (from: number, body: BodyInit) =>
        fetch(url, {
          method: 'PATCH',
          headers: {
            ...tus,
            'content-type': 'application/offset+octet-stream',
            'upload-offset': String(from),
          },
          body,
          duplex: 'half',
        } as RequestInit);
      if (!complete && it.fault === 'stale-offset' && o.attempts === 1) {
        const r = await patch(offset + 7, it.bytes.subarray(offset + 7));
        o.patches++;
        if (r.status === 409) o.offsetConflicts++;
        continue;
      }
      if (!complete && it.fault === 'killed-upload' && o.attempts === 1) {
        const cut = Math.floor(size / 2);
        const part = it.bytes.subarray(offset, cut);
        const broken = new ReadableStream<Uint8Array>({
          start(ctl) {
            ctl.enqueue(part);
            setTimeout(() => ctl.error(new Error('app killed')), 30);
          },
        });
        o.patches++;
        await patch(offset, broken).catch(() => undefined);
        o.killedRequests++;
        continue;
      }
      if (!complete) {
        const r = await patch(offset, it.bytes.subarray(offset));
        o.patches++;
        if (r.status === 423) {
          o.lockWaits++;
          await sleep(500);
          continue;
        }
        if (r.status === 409) {
          o.offsetConflicts++;
          continue;
        }
        offset = Number(r.headers.get('upload-offset'));
        if (r.status !== 204 || offset < size) continue;
      }
      // Wait for the seal, as the phone does (45 s there; 60 s here).
      for (let i = 0; i < 120; i++) {
        st = (await call('GET', `/captures/${it.body.captureId}/status`, meera.token)).json;
        if (st['onLedger'] || st['upload']?.state === 'FAILED') break;
        await sleep(500);
      }
      if (st['upload']?.state === 'FAILED') {
        o.lastFailure = String(st['upload']?.failureCode);
        o.serverFailures.push(o.lastFailure);
      }
    }
    if (it.fault === 'replay-10')
      for (let i = 0; i < 10; i++) {
        const d = await call('POST', '/captures', meera.token, it.body);
        o.declares++;
        uploads.add(String(d.json['upload']?.id));
      }
    o.uploadIds = uploads.size;
    o.onLedger = st['onLedger'] === true;
    o.evidenceId = (st['evidenceId'] as string | undefined) ?? null;
    o.evidenceCode = (st['evidenceCode'] as string | undefined) ?? null;
    o.syncMs = Date.now() - t0;
    outcomes.push(o);
    console.log(
      `  ${o.onLedger ? '✓' : '✗'} #${o.n + 1} ${o.fault.padEnd(13)} attempts ${o.attempts}, uploads ${o.uploadIds}, ` +
        `409 ${o.offsetConflicts}, 423 ${o.lockWaits}` +
        (o.serverFailures.length
          ? `, server failed ${o.serverFailures.join(',')} then retried`
          : '') +
        ` → ${String(o.evidenceCode)} (${o.syncMs} ms)`,
    );
  }

  // Duplicates: evidence rows in the case beyond one per capture.
  const listed: Json[] = [];
  for (let cursor: string | undefined; ;) {
    const page = await call(
      'GET',
      `/cases/${caseId}/evidence?limit=100${cursor ? `&cursor=${cursor}` : ''}`,
      meera.token,
    );
    listed.push(...((page.json['items'] as Json[] | undefined) ?? []));
    cursor = page.json['nextCursor'] as string | undefined;
    if (!cursor) break;
  }
  // Hash consistency: registered hash, re-downloaded content and the storage check all match the phone's bytes.
  const hashes: Array<{ n: number; registered: boolean; content: boolean; verified: string }> = [];
  for (const o of outcomes) {
    const it = items[o.n];
    if (!o.evidenceId || !it) continue;
    const local = sha(it.bytes);
    const ev = await call('GET', `/evidence/${o.evidenceId}`, meera.token);
    const content = await fetch(`${BASE}/evidence/${o.evidenceId}/content`, {
      headers: { authorization: `Bearer ${meera.token}`, 'x-client': 'mobile' },
    });
    const got = content.ok
      ? sha(new Uint8Array(await content.arrayBuffer()))
      : `HTTP ${content.status}`;
    const v = await call('POST', `/evidence/${o.evidenceId}/verify`, meera.token, undefined, {
      'idempotency-key': randomUUID(),
    });
    hashes.push({
      n: o.n,
      registered: ev.json['sha256'] === local,
      content: got === local,
      verified: String(v.json['integrity']),
    });
  }

  await call(
    'DELETE',
    `/devices/${deviceId}?reason=${encodeURIComponent('E7 evaluation finished')}`,
    kavya.token,
  );

  const ok = outcomes.filter((o) => o.onLedger).length;
  const duplicates =
    listed.length - new Set(outcomes.filter((o) => o.evidenceId).map((o) => o.evidenceId)).size;
  const multiUpload = outcomes.filter((o) => o.uploadIds !== 1).length;
  const consistent = hashes.filter(
    (h) => h.registered && h.content && h.verified === 'VERIFIED',
  ).length;
  const byFault = FAULTS.map((f) => {
    const rows = outcomes.filter((o) => o.fault === f);
    return {
      fault: f,
      captures: rows.length,
      succeeded: rows.filter((o) => o.onLedger).length,
      meanAttempts: rows.length ? rows.reduce((s, o) => s + o.attempts, 0) / rows.length : 0,
      declares: rows.reduce((s, o) => s + o.declares, 0),
      offsetConflicts: rows.reduce((s, o) => s + o.offsetConflicts, 0),
      lockWaits: rows.reduce((s, o) => s + o.lockWaits, 0),
      serverFailures: rows.reduce((s, o) => s + o.serverFailures.length, 0),
    };
  });
  const sorted = outcomes.map((o) => o.syncMs).sort((a, b) => a - b);
  const pct = (p: number) =>
    sorted[Math.min(sorted.length - 1, Math.floor((p / 100) * sorted.length))] ?? 0;
  const result = {
    experiment: 'E7',
    scope: 'protocol level: a client that follows the mobile sync queue, against the running stack',
    ranAt: new Date().toISOString(),
    seed: SEED,
    captures: N,
    successRate: ok / N,
    duplicates,
    capturesWithMoreThanOneUpload: multiUpload,
    hashConsistent: consistent,
    hashChecked: hashes.length,
    syncMs: { p50: pct(50), p95: pct(95) },
    rateLimitWaits: rateWaits,
    serverFailuresRecovered: outcomes.flatMap((o) => (o.onLedger ? o.serverFailures : [])),
    serverFailuresUnrecovered: outcomes.flatMap((o) => (o.onLedger ? [] : o.serverFailures)),
    byFault,
    outcomes,
    hashes,
  };
  const pass = ok === N && duplicates === 0 && multiUpload === 0 && consistent === N;
  mkdirSync('docs/evaluation', { recursive: true });
  writeFileSync('docs/evaluation/E7-offline-sync.json', JSON.stringify(result, null, 2) + '\n');
  writeFileSync(
    'docs/evaluation/E7-offline-sync.md',
    [
      '# E7 Offline sync',
      '',
      `Run ${result.ranAt} · seed ${SEED} · ${N} synthetic captures · \`make eval-E7\``,
      '',
      "**Scope.** A client that follows the phone's sync protocol (idempotent declare, tus HEAD/PATCH resume, " +
        'status poll, at most 10 attempts) runs against the full stack with injected faults. It does not drive ' +
        'the Flutter app: airplane mode and force-stopping the real app are the manual check below.',
      '',
      '| Metric | Result | Target |',
      '| --- | --- | --- |',
      `| Success rate | ${ok}/${N} (${((100 * ok) / N).toFixed(1)}%) | 100% |`,
      `| Duplicate evidence rows | ${duplicates} | 0 |`,
      `| Captures with more than one upload | ${multiUpload} | 0 |`,
      `| Hash consistency (registered = re-downloaded = storage check = phone) | ${consistent}/${hashes.length} | all |`,
      `| Sync time p50 / p95 | ${pct(50)} / ${pct(95)} ms | — |`,
      `| Server-side failures after all bytes arrived (recovered by the retry) | ${result.serverFailuresRecovered.length}${result.serverFailuresRecovered.length ? ` (${[...new Set(result.serverFailuresRecovered)].join(', ')})` : ''} | reported, not hidden |`,
      '',
      '| Fault | Captures | Registered | Mean attempts | Declares | 409 offset | 423 lock | Server failures |',
      '| --- | --- | --- | --- | --- | --- | --- | --- |',
      ...byFault.map(
        (f) =>
          `| ${f.fault} | ${f.captures} | ${f.succeeded} | ${f.meanAttempts.toFixed(1)} | ${f.declares} | ${f.offsetConflicts} | ${f.lockWaits} | ${f.serverFailures} |`,
      ),
      '',
      '## Manual check on a phone (not automated)',
      '',
      '1. Turn on airplane mode, capture three items in one case, and confirm the queue shows them as waiting.',
      '2. Turn off airplane mode; while the first item is uploading, force-stop the app.',
      '3. Open the app again; the queue resumes and all three reach "On ledger".',
      '4. In the web workspace, the case lists exactly three new items with the fingerprints shown on the phone.',
      '',
      'Record the phone model, Android version and result alongside this report when it is done.',
      '',
    ].join('\n'),
  );
  console.log(
    `\n${pass ? '✓' : '✗'} E7: ${ok}/${N} registered, ${duplicates} duplicates, ${multiUpload} multi-upload captures, ` +
      `${consistent}/${hashes.length} hash-consistent → docs/evaluation/E7-offline-sync.md`,
  );
  if (!pass) process.exitCode = 1;
}

main().catch((e: unknown) => {
  console.error(e instanceof Error ? e.message : e);
  process.exitCode = 1;
});
