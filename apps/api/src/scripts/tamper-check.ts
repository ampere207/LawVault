// P2.6 acceptance on the running stack (`make tamper-check`, with `make ai-worker` running): synthetic photos with
// injected inconsistencies go through upload -> content analysis -> tamper screening; checks the flags appear
// labelled "flagged for review" with rule set and version, the clean photo has none, registration is not blocked,
// and a review is recorded.
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const dir = process.argv[2] ?? 'infra/.data/tamper-fixtures';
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

async function upload(token: string, caseId: string, file: string, mimeType: string) {
  const bytes = readFileSync(join(dir, file));
  const init = await call('POST', `/cases/${caseId}/uploads`, token, {
    filename: file,
    mimeType,
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: `Tamper fixture ${file}`,
  });
  if (init.status !== 201) throw new Error(`declare ${file}: ${init.status}`);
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
  for (let i = 0; i < 120; i++) {
    const u = await call('GET', `/uploads/${String(init.json['id'])}`, token);
    if (u.json['evidenceId']) return { id: String(u.json['evidenceId']), sha256: sha(bytes) };
    if (u.json['state'] === 'FAILED') throw new Error(`${file}: ${String(u.json['failureCode'])}`);
    await sleep(500);
  }
  throw new Error(`${file}: not finalized`);
}

async function analysed(token: string, id: string): Promise<Json> {
  for (let i = 0; i < 600; i++) {
    const a = await call('GET', `/evidence/${id}/analysis`, token);
    const status = a.json['jobs']?.[0]?.status as string | undefined;
    if (status && status !== 'QUEUED' && status !== 'RUNNING') {
      // Derivatives reach the ledger shortly after the job finishes.
      if ((a.json['derivatives'] as Json[]).every((d) => d['onLedger']) || i > 590) return a.json;
    }
    await sleep(1000);
  }
  throw new Error(`analysis of ${id} did not finish (is make ai-worker running?)`);
}

type Flag = { kind: string; rule: string; status: string; modelVersion: string; engine: string };

async function flags(token: string, caseId: string, evidenceId: string): Promise<Flag[]> {
  const r = await call(
    'GET',
    `/cases/${caseId}/anomalies?status=all&evidenceId=${evidenceId}`,
    token,
  );
  if (r.status !== 200) throw new Error(`anomalies: ${r.status}`);
  return r.json['items'] as Flag[];
}

async function main() {
  console.log('LawVault P2.6 tamper-screening check (dev stack + host AI worker)\n');
  const token = await signIn('meera.investigator');
  const c = await call('POST', '/cases', token, {
    title: 'Tamper check (synthetic fixtures)',
    policeStation: 'Cubbon Park PS',
    offenceSections: ['BNS 318'],
  });
  const caseId = String(c.json['id']);

  const edited = await upload(token, caseId, 'edited.jpg', 'image/jpeg');
  const renamed = await upload(token, caseId, 'receipt.png', 'image/png');
  const clean = await upload(token, caseId, 'clean.jpg', 'image/jpeg');
  for (const e of [edited, renamed, clean]) {
    const a = await analysed(token, e.id);
    const tamper = (a['runs'] as Json[]).find((r) => r['pipeline'] === 'tamper');
    check(
      tamper?.['status'] === 'SUCCEEDED',
      `screening run recorded with provenance (${String(tamper?.['toolVersion'])})`,
    );
  }

  console.log('▸ Edited photo (editor in EXIF Software, capture time after receipt)');
  const fe = await flags(token, caseId, edited.id);
  const rules = new Set(fe.map((f) => f.rule));
  check(rules.has('editing-software'), 'editing-software flagged');
  check(rules.has('exif-after-receipt'), 'exif-after-receipt flagged');
  check(
    fe.every(
      (f) =>
        f.status === 'OPEN' &&
        f.engine === 'lawvault-tamper' &&
        /^(tamper-rules|ela-block)-/.test(f.modelVersion),
    ),
    'flags are open for review and carry the engine and version',
  );

  console.log('▸ JPEG named .png');
  const fr = await flags(token, caseId, renamed.id);
  check(
    fr.some((f) => f.rule === 'container-vs-extension' && f.kind === 'FORMAT_CHANGE'),
    'container-vs-extension flagged',
  );

  console.log('▸ Clean photo');
  const fc = await flags(token, caseId, clean.id);
  check(
    fc.filter((f) => f.kind !== 'ELA_SUSPECT').length === 0,
    `no metadata flags (${fc.map((f) => f.rule).join(', ') || 'none'})`,
  );

  console.log('▸ Registration not blocked, review recorded');
  const ev = await call('GET', `/evidence/${edited.id}`, token);
  check(
    ev.status === 200 && ev.json['status'] !== 'QUARANTINED',
    `edited photo is registered (${String(ev.json['status'])})`,
  );
  const target = fe.find((f) => f.rule === 'editing-software') as
    (Flag & { id: string }) | undefined;
  if (target) {
    const r = await call('POST', `/anomalies/${target.id}/review`, token, {
      decision: 'ESCALATE',
      note: 'Tamper check: send to the image examiner.',
    });
    check(r.status === 200 && r.json['status'] === 'ESCALATED', 'escalation recorded');
  }

  console.log(`\n${failures === 0 ? '✓ P2.6 checks passed' : `✗ ${failures} check(s) failed`}`);
  process.exit(failures === 0 ? 0 : 1);
}

void main().catch((e: unknown) => {
  console.error(e);
  process.exit(1);
});
