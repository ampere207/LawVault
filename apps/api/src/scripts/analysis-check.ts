// P2.3 acceptance on the running stack (`make analysis-check`, with `make ai-worker` running): synthetic photo,
// video and text go through upload → content analysis; checks the original hash is unchanged, every run carries
// provenance tied to it, derivatives are on the ledger with lineage, and the fixtures yield the expected content.
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const dir = process.argv[2] ?? 'infra/.data/analysis-fixtures';
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const registry = readFileSync('services/ai/models/registry.yaml', 'utf8');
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
    title: `Analysis fixture ${file}`,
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

const content = (a: Json, kind: string): Json[] =>
  (a['extracted'] as Json[])
    .filter((x) => x['kind'] === kind)
    .map((x) => ({ ...x, c: x['contentJson'] ? JSON.parse(String(x['contentJson'])) : null }));

function common(a: Json, original: string, label: string) {
  const runs = a['runs'] as Json[];
  check(a['originalSha256'] === original, `${label}: original SHA-256 unchanged`);
  check(
    runs.length > 0 &&
      runs.every(
        (r) => r['inputSha256'][0] === original && /^[0-9a-f]{64}$/.test(r['configSha256']),
      ),
    `${label}: ${runs.length} provenance runs, all tied to the original hash`,
  );
  const ders = a['derivatives'] as Json[];
  if (ders.length)
    check(
      ders.every((d) => d['onLedger']),
      `${label}: ${ders.length} derivatives registered on the ledger (${ders.map((d) => d['code']).join(', ')})`,
    );
  for (const r of runs.filter((x) => x['modelWeightsSha256']))
    check(
      registry.includes(String(r['modelWeightsSha256'])),
      `${label}: ${r['pipeline']} used pinned weights (${String(r['modelName'])})`,
    );
}

async function main() {
  console.log('LawVault P2.3 content-intelligence check (dev stack + host AI worker)\n');
  const token = await signIn('meera.investigator');
  const c = await call('POST', '/cases', token, {
    title: 'Analysis check (synthetic fixtures)',
    policeStation: 'Cubbon Park PS',
    offenceSections: ['BNS 304'],
  });
  const caseId = String(c.json['id']);

  console.log('▸ Photo with a plate, a phone number and EXIF');
  const img = await upload(token, caseId, 'notice.jpg', 'image/jpeg');
  const ai = await analysed(token, img.id);
  check(ai['jobs'][0]['status'] === 'SUCCEEDED', `job ${String(ai['jobs'][0]['status'])}`);
  common(ai, img.sha256, 'photo');
  const ocr = content(ai, 'OCR_TEXT')[0];
  check(String(ocr?.['text'] ?? '').includes('KA 09 AB 1234'), 'OCR read the plate text');
  const ents = (content(ai, 'ENTITIES')[0]?.['c']?.entities ?? []) as Json[];
  check(
    ents.some((e) => e['type'] === 'VEHICLE_NUMBER' && e['normalized'] === 'KA 09 AB 1234') &&
      ents.some((e) => e['type'] === 'PHONE' && e['normalized'] === '+919876543210'),
    'entities: vehicle number and phone',
  );
  const exif = content(ai, 'EXIF')[0]?.['c']?.summary as Json | undefined;
  check(exif?.['DateTimeOriginal'] === '2026:12:01 14:03:11', 'EXIF capture time read');
  check(
    content(ai, 'ELA').length === 1 && content(ai, 'PHASH').length === 1,
    'ELA heatmap and pHash',
  );
  const objRun = (ai['runs'] as Json[]).find((r) => r['pipeline'] === 'objects');
  check(
    objRun?.['status'] === 'SUCCEEDED' && content(ai, 'OBJECTS').length === 1,
    `object detection ran (YOLO26n): ${String(objRun?.['status'])}`,
  );
  const derivative = (ai['derivatives'] as Json[])[0];
  if (derivative) {
    const d = await call('GET', `/evidence/${String(derivative['id'])}`, token);
    check(
      d.json['source'] === 'DERIVED',
      `derivative ${String(d.json['code'])} is DERIVED evidence`,
    );
  }

  console.log('\n▸ Video: keyframes, detections, audio track');
  const vid = await upload(token, caseId, 'clip.mp4', 'video/mp4');
  const av = await analysed(token, vid.id);
  check(av['jobs'][0]['status'] === 'SUCCEEDED', `job ${String(av['jobs'][0]['status'])}`);
  common(av, vid.sha256, 'video');
  const kf = (content(av, 'KEYFRAMES')[0]?.['c']?.keyframes ?? []) as Json[];
  check(kf.length >= 3, `${kf.length} scene keyframes (3 scenes in the fixture)`);
  const media = content(av, 'MEDIA_INFO');
  check(media.filter((m) => m['c']?.['format']).length === 1, 'ffprobe media info');
  check(
    media.some((m) => Array.isArray(m['c']?.['segments'])),
    'keyframe resolution segments (splice screening)',
  );
  const tr = (av['runs'] as Json[]).find((r) => r['pipeline'] === 'transcript');
  check(
    tr?.['status'] === 'SUCCEEDED' && registry.includes(String(tr['modelWeightsSha256'])),
    `Whisper ran on the audio track with pinned weights (${tr ? (tr['warnings'] as string[]).join('; ') || 'speech found' : 'missing'})`,
  );

  console.log('\n▸ Text notes: entities');
  const txt = await upload(token, caseId, 'notes.txt', 'text/plain');
  const at = await analysed(token, txt.id);
  common(at, txt.sha256, 'text');
  const te = ((content(at, 'ENTITIES')[0]?.['c']?.entities ?? []) as Json[]).map((e) => e['type']);
  for (const t of ['PHONE', 'EMAIL', 'UPI_ID', 'IMEI', 'IP_ADDRESS', 'VEHICLE_NUMBER'])
    check(te.includes(t), `entity ${t}`);

  console.log(`\n${failures === 0 ? '✓ P2.3 checks passed' : `✗ ${failures} check(s) failed`}`);
  process.exit(failures === 0 ? 0 : 1);
}

void main().catch((e: unknown) => {
  console.error(e);
  process.exit(1);
});
