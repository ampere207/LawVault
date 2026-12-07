// P3.4 acceptance on the running stack (`make compliance-check`): a search/seizure task completed with only a photo
// shows the R-BNSS105 warning; linking a video recording clears it. Leaves a "Compliance check" case for the UI.
import { createHash, randomBytes } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const sha = (b: Buffer) => createHash('sha256').update(b).digest('hex');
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

async function signIn(username: string): Promise<{ token: string; userId: string }> {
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
    if (v.status === 200) {
      return { token: v.json['accessToken'] as string, userId: v.json['user']['id'] as string };
    }
    await sleep(31_000 - (Date.now() % 30_000));
  }
  throw new Error(`sign-in failed for ${username}`);
}

async function upload(token: string, caseId: string, filename: string, mimeType: string) {
  const bytes = randomBytes(4096);
  const init = await call('POST', `/cases/${caseId}/uploads`, token, {
    filename,
    mimeType,
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: filename,
  });
  if (init.status !== 201) throw new Error(`declare ${filename}: ${init.status}`);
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
    if (u.json['evidenceId']) return String(u.json['evidenceId']);
    if (u.json['state'] === 'FAILED')
      throw new Error(`${filename}: ${String(u.json['failureCode'])}`);
    await sleep(500);
  }
  throw new Error(`${filename}: not finalized`);
}

async function bnss105(token: string, caseId: string) {
  const r = await call('GET', `/cases/${caseId}/compliance`, token);
  if (r.status !== 200) throw new Error(`compliance: ${r.status}`);
  return (r.json['results'] as Json[]).find((x) => x['ruleId'] === 'R-BNSS105') as Json;
}

async function task(
  token: string,
  caseId: string,
  title: string,
  assigneeId: string,
  evidence: string[],
) {
  const t = await call('POST', `/cases/${caseId}/tasks`, token, {
    title,
    kind: 'SEARCH_SEIZURE',
    lat: 12.3207,
    lon: 76.6395,
    radiusM: 60,
    assigneeId,
  });
  if (t.status !== 201) throw new Error(`task: ${t.status} ${JSON.stringify(t.json)}`);
  const done = await call('POST', `/tasks/${String(t.json['id'])}/complete`, token, {
    evidenceIds: evidence,
    note: 'Search completed; seizure list signed by two witnesses.',
  });
  if (done.status !== 200) throw new Error(`complete: ${done.status}`);
  return String(t.json['id']);
}

async function main() {
  const meera = await signIn('meera.investigator');
  const c = await call('POST', '/cases', meera.token, {
    title: 'Compliance check — godown search',
    description:
      'P3.4 acceptance: search and seizure at a godown, recorded with and without video.',
    policeStation: 'Mandi PS',
    offenceSections: [],
  });
  if (c.status !== 201) throw new Error(`case: ${c.status}`);
  const caseId = String(c.json['id']);
  console.log(`Case ${String(c.json['code'])} (${caseId})`);

  const photo = await upload(meera.token, caseId, 'seizure-list.jpg', 'image/jpeg');
  const first = await task(meera.token, caseId, 'Search the godown (photo only)', meera.userId, [
    photo,
  ]);
  const r1 = await bnss105(meera.token, caseId);
  check(
    r1['status'] === 'FLAG' && r1['severity'] === 'WARN',
    `R-BNSS105 warns for the task with no audio-video recording (${String(r1['status'])} ${String(r1['severity'])})`,
  );
  check(
    (r1['findings'] as Json[]).some((f) => (f['taskIds'] as string[]).includes(first)),
    'the warning names that task',
  );
  check(
    r1['legalRef']?.['citation'] === 'BNSS §105',
    `cites ${String(r1['legalRef']?.['citation'])}: ${String(r1['legalRef']?.['title'] ?? 'not in corpus')}`,
  );

  const video = await upload(meera.token, caseId, 'search-recording.mp4', 'video/mp4');
  const second = await task(
    meera.token,
    caseId,
    'Search the second shed (with video)',
    meera.userId,
    [video],
  );
  const r2 = await bnss105(meera.token, caseId);
  const flagged = (r2['findings'] as Json[]).flatMap((f) => f['taskIds'] as string[]);
  check(!flagged.includes(second), 'a search task with a linked video is not flagged');
  check(flagged.includes(first), 'the photo-only task is still flagged');

  console.log(failures ? `\n${failures} check(s) failed` : '\nAll checks passed');
  process.exit(failures ? 1 : 0);
}

main().catch((e: unknown) => {
  console.error(e);
  process.exit(1);
});
