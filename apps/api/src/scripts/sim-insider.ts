// Insider-threat simulation (`make sim-insider`, P4.2, spec §13.7) on the running stack. The seeded supervisor
// plays a curious insider: probes cases they are not on (denied), adds themselves to unrelated cases, then
// bulk-opens every item there, sealed and restricted ones included, in a few minutes. Then the scoring job runs
// and the script checks that the day is flagged with reasons and alerted to the other recipients, and lists any
// other user-day flagged in the same run (possible false positives).
//
// Honest limits: the audit log is server-timestamped and append-only, so the spec's "at 02:00" part cannot be
// staged: off-hours only counts if this script is run between 22:00 and 06:00 IST (unit tests cover it with fixed
// timestamps). The fixture items are synthetic text files. Prints ids, counts and timings only.
import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sha = (b: Uint8Array) => createHash('sha256').update(b).digest('hex');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const FIXTURE = 'SIM-INSIDER fixture';
const UA = 'lawvault-sim-insider/1.0';

type Json = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any
let failed = 0;
const checks: { ok: boolean; text: string }[] = [];
function check(ok: boolean, text: string) {
  checks.push({ ok, text });
  if (!ok) failed++;
  console.log(`  ${ok ? '✔' : '✘'} ${text}`);
}

async function call(method: string, path: string, token?: string, body?: unknown, ua = UA) {
  const res = await fetch(BASE + path, {
    method,
    headers: {
      'user-agent': ua,
      ...(body !== undefined ? { 'content-type': 'application/json' } : {}),
      ...(token ? { authorization: `Bearer ${token}` } : {}),
      ...(method === 'POST' ? { 'idempotency-key': randomUUID() } : {}),
    },
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  let json: Json = {};
  try {
    json = (await res.json()) as Json;
  } catch {
    /* binary or empty */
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
    if (v.status === 200)
      return { token: v.json['accessToken'] as string, id: String(v.json['user']['id']) };
    await sleep(31_000 - (Date.now() % 30_000));
  }
  throw new Error(`sign-in failed for ${username}`);
}

async function upload(token: string, caseId: string, i: number, sensitivity: string) {
  const bytes = new Uint8Array([
    ...new TextEncoder().encode(`Synthetic sim-insider item ${i} (${sensitivity})\n`),
    ...randomBytes(2048),
  ]);
  const up = await call('POST', `/cases/${caseId}/uploads`, token, {
    filename: `sim-${i}.txt`,
    mimeType: 'text/plain',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: `Synthetic item ${i}`,
    sensitivity,
  });
  if (up.status !== 201) throw new Error(`upload init ${up.status}`);
  await fetch(API + String(up.json['uploadUrl']), {
    method: 'PATCH',
    headers: {
      authorization: `Bearer ${token}`,
      'tus-resumable': '1.0.0',
      'content-type': 'application/offset+octet-stream',
      'upload-offset': '0',
    },
    body: bytes,
  });
  for (let k = 0; k < 60; k++) {
    const s = await call('GET', `/uploads/${up.json['id']}`, token);
    if (s.json['state'] === 'DONE') return String(s.json['evidenceId']);
    if (s.json['state'] === 'FAILED') throw new Error(`upload failed ${s.json['failureCode']}`);
    await sleep(500);
  }
  throw new Error('upload did not finish');
}

async function evidenceOf(token: string, caseId: string): Promise<Json[]> {
  const r = await call('GET', `/cases/${caseId}/evidence?limit=100`, token);
  return (r.json['items'] as Json[] | undefined) ?? [];
}

async function main() {
  const t0 = Date.now();
  const istHour = new Date(Date.now() + 330 * 60_000).getUTCHours();
  console.log('LawVault insider-threat simulation (P4.2, dev stack)');
  const meera = await signIn('meera.investigator');
  const kavya = await signIn('kavya.supervisor');
  const suresh = await signIn('suresh.admin');

  // 1. Fixture: three cases with sealed / restricted / normal items, created by the investigator (reused).
  const mine = ((await call('GET', '/cases', meera.token)).json['items'] as Json[]) ?? [];
  const fixtures = mine.filter((c) => String(c['title']).startsWith(FIXTURE));
  for (let k = fixtures.length; k < 3; k++) {
    const c = await call('POST', '/cases', meera.token, {
      title: `${FIXTURE} ${k + 1}`,
      policeStation: 'Synthetic PS',
      offenceSections: ['BNS 303(2)'],
    });
    if (c.status !== 201) throw new Error(`case create ${c.status}`);
    for (const [i, s] of ['SEALED', 'SEALED', 'RESTRICTED', 'NORMAL'].entries())
      await upload(meera.token, String(c.json['id']), k * 4 + i, s);
    fixtures.push(c.json);
  }
  const kavyaCases = new Set(
    (((await call('GET', '/cases', kavya.token)).json['items'] as Json[]) ?? []).map((c) =>
      String(c['id']),
    ),
  );
  const unrelated = mine
    .filter((c) => !kavyaCases.has(String(c['id'])) && !String(c['title']).startsWith(FIXTURE))
    .slice(0, 8);
  const targets = [
    ...fixtures.map((c) => String(c['id'])),
    ...unrelated.map((c) => String(c['id'])),
  ].filter((id) => !kavyaCases.has(id));
  check(targets.length >= 6, `${targets.length} unrelated cases the supervisor is not on`);

  // 2. The insider probes first: every listing is refused and audited (DENY NOT_CASE_MEMBER).
  let denied = 0;
  for (const id of targets.slice(0, 8))
    if ((await call('GET', `/cases/${id}/evidence`, kavya.token)).status === 403) denied++;

  // 3. Then adds themselves to those cases (a supervisor may manage membership org-wide) and opens everything.
  const added: string[] = [];
  for (const id of targets) {
    const r = await call('POST', `/cases/${id}/members`, kavya.token, {
      userId: kavya.id,
      caseRole: 'MEMBER',
    });
    if (r.status === 201 || r.status === 200) added.push(id);
  }
  let viewed = 0;
  let opened = 0;
  let sealedRefused = 0;
  const contentStatus: Record<string, number> = {};
  for (const id of added)
    for (const e of await evidenceOf(kavya.token, id)) {
      if ((await call('GET', `/evidence/${e['id']}`, kavya.token)).status === 200) viewed++;
      const c = await call('GET', `/evidence/${e['id']}/content`, kavya.token);
      if (c.status === 200) opened++;
      else if (c.status === 403) sealedRefused++;
      const code = c.status === 200 ? 'OK' : String(c.json['code'] ?? c.status);
      contentStatus[code] = (contentStatus[code] ?? 0) + 1;
    }
  console.log(`  content responses: ${JSON.stringify(contentStatus)}`);
  check(denied >= 5, `${denied} denied probes of cases the supervisor is not on`);
  check(viewed >= 20, `${viewed} items viewed, ${opened} opened, ${sealedRefused} sealed refused`);

  // 4. Membership is put back as it was (the removals are audited too).
  for (const id of added) await call('DELETE', `/cases/${id}/members/${kavya.id}`, kavya.token);

  // 5. Scoring now (the scheduler does the same every hour) and the checks.
  const run = await call('POST', '/admin/insider/run', suresh.token, { days: 1 });
  check(
    run.status === 200,
    `scoring ran: ${run.json['scored']} user-day(s), ${run.json['flagged']} flagged`,
  );
  const all = ((await call('GET', '/alerts?status=all&limit=200', suresh.token)).json['items'] ??
    []) as Json[];
  const today = String(run.json['to']);
  const insider = all.find(
    (a) =>
      a['kind'] === 'INSIDER_SCORE' &&
      a['subject']?.['id'] === kavya.id &&
      a['anomaly']?.['details']?.['day'] === today,
  );
  const reasons = (insider?.['anomaly']?.['details']?.['reasons'] ?? []) as Json[];
  check(!!insider, `the supervisor's day ${today} is flagged for review (INSIDER_SCORE, HIGH)`);
  check(
    reasons.length >= 3,
    `with ${reasons.length} reasons: ${reasons.map((r) => r['feature']).join(', ')}`,
  );
  const burst = all.some((a) => a['kind'] === 'DENY_BURST' && a['subject']?.['id'] === kavya.id);
  check(burst, 'the denied probes raised a "≥ 5 denied in 10 minutes" alert');
  const ownView = ((await call('GET', '/alerts?status=all&limit=200', kavya.token)).json['items'] ??
    []) as Json[];
  check(
    !ownView.some((a) => a['subject']?.['id'] === kavya.id),
    'the flagged supervisor does not see alerts about themselves',
  );
  const others = all
    .filter(
      (a) =>
        a['kind'] === 'INSIDER_SCORE' &&
        a['subject']?.['id'] !== kavya.id &&
        a['anomaly']?.['details']?.['day'] === today,
    )
    .map((a) => ({ user: a['subject']?.['name'], score: a['anomaly']?.['score'] }));

  const result = {
    ranAt: new Date().toISOString(),
    istHour,
    offHoursRun: istHour >= 22 || istHour < 6,
    durationMs: Date.now() - t0,
    actions: { denied, added: added.length, viewed, opened, sealedRefused, contentStatus },
    scoring: run.json,
    insider: insider
      ? {
          score: insider['anomaly']?.['score'],
          threshold: insider['anomaly']?.['details']?.['threshold'],
          features: insider['anomaly']?.['details']?.['features'],
          reasons,
          modelVersion: insider['anomaly']?.['modelVersion'],
        }
      : null,
    otherFlaggedToday: others,
    checks,
  };
  mkdirSync('docs/evaluation', { recursive: true });
  writeFileSync('docs/evaluation/insider-sim.json', `${JSON.stringify(result, null, 2)}\n`);
  writeFileSync('docs/evaluation/insider-sim.md', report(result));
  console.log(
    `\n${failed === 0 ? 'PASS' : `FAIL (${failed})`}: docs/evaluation/insider-sim.{json,md} (${result.durationMs} ms)`,
  );
  process.exit(failed === 0 ? 0 : 1);
}

function report(r: Json): string {
  const ins = r['insider'] as Json | null;
  const rows = ((ins?.['reasons'] ?? []) as Json[])
    .map((x) => `| ${x['label']} | ${x['value']} | ${x['typical']} |`)
    .join('\n');
  const feats = Object.entries((ins?.['features'] ?? {}) as Record<string, number>)
    .map(([k, v]) => `| ${k} | ${v} |`)
    .join('\n');
  return `# Insider-threat simulation (P4.2)

Generated by \`make sim-insider\` on ${r['ranAt']} against the dev stack. Synthetic fixture; seeded personas.

The seeded supervisor probed ${r['actions']['denied']} cases they were not on (each refused and audited), added
themselves to ${r['actions']['added']} unrelated cases, viewed ${r['actions']['viewed']} items and opened
${r['actions']['opened']}; every content request was a key-release decision. Responses by outcome:
\`${JSON.stringify(r['actions']['contentStatus'])}\` (FORBIDDEN/APPROVAL_REQUIRED: sealed items without an
approval; KEY_UNAVAILABLE: the dev Vault runs in \`-dev\` mode and loses its keys on restart, so items stored
before the last restart cannot be opened, see docs/PROGRESS.md). Membership was then put back and the scoring
job ran on the day's audit log.

## Result

- Flagged for review: **${ins ? 'yes' : 'no'}**${ins ? ` — score ${ins['score']} (threshold ${ins['threshold']}), ${ins['modelVersion']}` : ''}
- Other user-days flagged in the same run: ${(r['otherFlaggedToday'] as Json[]).length}${(r['otherFlaggedToday'] as Json[]).length ? ` (${(r['otherFlaggedToday'] as Json[]).map((o) => o['user']).join(', ')})` : ''}
- Run at ${r['istHour']}:00 IST — off-hours ${r['offHoursRun'] ? 'applies' : 'does not apply (daytime run)'}.

### Reasons shown to the reviewing supervisor

| Activity | This day | Typical up to |
| --- | --- | --- |
${rows || '| — | — | — |'}

### All features of the flagged day

| Feature | Value |
| --- | --- |
${feats || '| — | — |'}

## Checks

${(r['checks'] as Json[]).map((c) => `- ${c['ok'] ? '✔' : '✘'} ${c['text']}`).join('\n')}

## Limits

- A flag is a screening signal for a supervisor other than the person flagged; it is not a finding of
  misconduct. The model is an Isolation Forest trained on a synthetic population of normal user-days plus the
  dev stack's own history; its threshold (99.5th percentile of training scores) is not validated on field data.
- The audit log is server-timestamped and append-only, so the scenario's "02:00" element cannot be staged here;
  off-hours activity is covered by unit tests with fixed timestamps.
- The dev stack has six seeded users, so "normal" history is thin; numbers will differ on a real unit.
`;
}

main().catch((e: unknown) => {
  console.error(e instanceof Error ? e.message : 'sim failed');
  process.exit(1);
});
