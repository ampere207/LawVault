// E5 integrity & custody correctness on the running stack (`make eval-E5`, spec §22.1). Faults are injected one
// condition at a time into a fresh synthetic case, and each must be detected (or, for append-only records, refused):
//   A. clean control        every item verifies; no false alarms
//   B. modified file        a changed copy presented for verification (bit flip, 1 byte appended, 1 byte cut)
//   C. modified stored copy both stored copies substituted (sim-tamper): verify → MISMATCH, content blocked
//   D. missing replica      S3 replica deleted: integrity scan → MISSING
//   E. corrupt replica      S3 replica rewritten one byte different: integrity scan → CORRUPT
//   F. DB record edited     the registered SHA-256 changed in Postgres (compromised DBA): ledger check → DIFFERS
//   G. history edits        UPDATE / DELETE / TRUNCATE on custody, audit and integrity-check rows (rolled back)
//   H. custody gaps         the compliance rules over generated custody histories (pure; time cannot be faked live)
// Detection delay = injection → the response that reported it. Writes docs/evaluation/E5-integrity.{json,md}.
// Prints codes, counts and timings only.
import { execFileSync } from 'node:child_process';
import { createHash, randomBytes } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { generate } from 'otplib';
import {
  CHECKS,
  complianceRules,
  type CaseSnapshot,
  type SnapEvidence,
} from '../modules/legal/compliance/engine';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const sha = (b: Buffer | Uint8Array) => createHash('sha256').update(b).digest('hex');
const COMPOSE = [
  'compose',
  '-f',
  'infra/docker-compose.yml',
  '--env-file',
  'infra/.env',
  '--profile',
  'core',
];
const N = Number(process.env['E5_N'] ?? 4);
let rateWaitMs = 0;

type Json = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any
type Row = {
  condition: string;
  trials: number;
  detected: number;
  falseAlarms: number;
  delaysMs: number[];
  how: string;
};
const rows: Row[] = [];
let failures = 0;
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
    /* binary or empty */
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

interface Item {
  id: string;
  code: string;
  bytes: Buffer;
}
async function upload(token: string, caseId: string, i: number): Promise<Item> {
  const bytes = Buffer.concat([Buffer.from(`E5 synthetic item ${i}\n`), randomBytes(32 * 1024)]);
  const init = await call('POST', `/cases/${caseId}/uploads`, token, {
    filename: `e5-${i}.bin`,
    mimeType: 'application/octet-stream',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: `E5 item ${i}`,
  });
  if (init.status !== 201) throw new Error(`upload init ${init.status}`);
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
      return { id: String(u.json['evidenceId']), code: String(ev.json['code']), bytes };
    }
    if (u.json['state'] === 'FAILED')
      throw new Error(`upload failed ${String(u.json['failureCode'])}`);
    await sleep(500);
  }
  throw new Error('upload not finalized');
}

const docker = (...args: string[]) =>
  execFileSync('docker', [...COMPOSE, ...args], { stdio: ['ignore', 'pipe', 'pipe'] }).toString();

/** Runs SQL as the application's DB user inside one transaction that is always rolled back. */
function sqlRolledBack(sql: string): { ok: boolean; error: string } {
  try {
    docker(
      'exec',
      '-T',
      'postgres',
      'psql',
      '-U',
      'lawvault',
      '-d',
      'lawvault',
      '-v',
      'ON_ERROR_STOP=1',
      '-q',
      '-c',
      `BEGIN; ${sql}; ROLLBACK;`,
    );
    return { ok: true, error: '' };
  } catch (e) {
    const err = String((e as { stderr?: Buffer }).stderr ?? '').split('\n')[0] ?? '';
    return { ok: false, error: err.replace(/^psql:[^E]*/, '').slice(0, 160) };
  }
}
function sql(statement: string) {
  return docker(
    'exec',
    '-T',
    'postgres',
    'psql',
    '-U',
    'lawvault',
    '-d',
    'lawvault',
    '-At',
    '-c',
    statement,
  );
}

function record(
  condition: string,
  how: string,
  trials: { detected: boolean; ms: number; falseAlarm?: boolean }[],
) {
  const r: Row = {
    condition,
    how,
    trials: trials.length,
    detected: trials.filter((t) => t.detected).length,
    falseAlarms: trials.filter((t) => t.falseAlarm).length,
    delaysMs: trials.map((t) => t.ms),
  };
  rows.push(r);
  check(
    condition.startsWith('A.') ? r.falseAlarms === 0 : r.detected === r.trials,
    `${condition}: ${condition.startsWith('A.') ? `${r.falseAlarms} false alarms in ${r.trials}` : `${r.detected}/${r.trials} detected`}`,
  );
}

// ---------------------------------------------------------------------------------------------- H. custody gaps
function custodyGapEval() {
  const H = 3600_000;
  const rule = complianceRules().rules.find((r) => r.check === 'custodyGap');
  const limit = rule?.params['hours'];
  if (!rule || limit === undefined)
    throw new Error('R-CUST-GAP with params.hours not found in rules.yaml');
  const now = new Date('2026-12-12T12:00:00Z');
  const base = (i: number): SnapEvidence => ({
    id: `e${i}`,
    code: `SYN-${i}`,
    title: 'synthetic',
    kind: 'ORIGINAL',
    mediaType: 'IMAGE',
    sensitivity: 'NORMAL',
    sha256: '0'.repeat(64),
    parentId: null,
    deviceId: null,
    currentHolderOrg: 'POLICE',
    currentHolderUserId: null,
    pendingSeq: null,
    capturedAt: null,
    capturedAtSource: null,
    hasLocation: false,
    hasTsa: false,
    createdAt: new Date(now.getTime() - 400 * H),
  });
  type Case = { label: string; gap: boolean; ev: SnapEvidence; custody: CaseSnapshot['custody'] };
  const cases: Case[] = [];
  let i = 0;
  const reg = (id: string, at: number) => ({
    evidenceId: id,
    seq: 1,
    type: 'REGISTERED',
    actorRole: 'INVESTIGATOR',
    fromOrg: null,
    toOrg: 'POLICE',
    refSeq: null,
    occurredAt: new Date(now.getTime() - at * H),
  });
  // Ages straddle the limit of rule R-CUST-GAP (rules.yaml) on both sides.
  const ages = [
    1,
    12,
    limit / 2,
    limit - 1,
    limit - 0.1,
    limit + 0.1,
    limit + 1,
    limit * 1.5,
    limit * 2.5,
    limit * 6,
  ];
  for (const age of ages) {
    // held, no transfer: never a gap
    const held = base(i++);
    cases.push({ label: 'held', gap: false, ev: held, custody: [reg(held.id, age)] });
    // transfer initiated `age` hours ago and still pending
    const p = { ...base(i++), pendingSeq: 2 };
    cases.push({
      label: 'pending transfer',
      gap: age > limit,
      ev: p,
      custody: [
        reg(p.id, age + 10),
        { ...reg(p.id, age), seq: 2, type: 'TRANSFER_INITIATED', fromOrg: 'POLICE', toOrg: 'FSL' },
      ],
    });
    // no recorded holder since the last event `age` hours ago
    const nh = { ...base(i++), currentHolderOrg: null };
    cases.push({ label: 'no holder', gap: age > limit, ev: nh, custody: [reg(nh.id, age)] });
  }
  const snap = (c: Case): CaseSnapshot => ({
    now,
    evidence: [c.ev],
    custody: c.custody,
    checks: [],
    certificates: [],
    tasks: [],
    approvals: [],
    derivatives: [],
  });
  const gapCheck = CHECKS['custodyGap'];
  const ackCheck = CHECKS['custodyAck'];
  if (!gapCheck || !ackCheck) throw new Error('compliance checks custodyGap/custodyAck not found');
  let tp = 0;
  let fn = 0;
  let fp = 0;
  let tn = 0;
  for (const c of cases) {
    const flagged = gapCheck(snap(c), rule.params).status === 'FLAG';
    if (c.gap && flagged) tp++;
    else if (c.gap) fn++;
    else if (flagged) fp++;
    else tn++;
  }
  // Unacknowledged transfers (R-CUST-ACK): initiated with no accept / reject / cancel referring to it.
  let ackTp = 0;
  let ackTn = 0;
  for (const closed of [null, 'TRANSFER_ACCEPTED', 'TRANSFER_REJECTED', 'TRANSFER_CANCELLED']) {
    const e = base(i++);
    const custody = [
      reg(e.id, 10),
      { ...reg(e.id, 5), seq: 2, type: 'TRANSFER_INITIATED', fromOrg: 'POLICE', toOrg: 'FSL' },
      ...(closed ? [{ ...reg(e.id, 1), seq: 3, type: closed, refSeq: 2 }] : []),
    ];
    const flagged =
      ackCheck({ ...snap({ label: '', gap: false, ev: e, custody }) }, {}).status === 'FLAG';
    if (!closed && flagged) ackTp++;
    if (closed && !flagged) ackTn++;
  }
  return {
    cases: cases.length,
    tp,
    fn,
    fp,
    tn,
    ackTp,
    ackTn,
    ages,
    limitHours: limit,
    rule: rule.id,
  };
}

async function main() {
  const t0 = Date.now();
  console.log(`E5 integrity & custody (N=${N} items per storage condition)`);
  const meera = await signIn('meera.investigator');
  const admin = await signIn('suresh.admin');
  const c = await call('POST', '/cases', meera, {
    title: `E5 integrity ${new Date().toISOString().slice(0, 16)}`,
    policeStation: 'Synthetic PS',
    offenceSections: ['BNS 303(2)'],
  });
  const caseId = String(c.json['id']);
  const items: Item[] = [];
  for (let i = 0; i < 5 * N; i++) items.push(await upload(meera, caseId, i));
  console.log(`case ${String(c.json['code'])}: ${items.length} items`);
  const verify = (id: string) => call('POST', `/evidence/${id}/verify`, meera, {});
  const scan = async () => {
    const r = await call('POST', '/admin/resilience/scan', admin, { kind: 'INTEGRITY' });
    if (r.status !== 200) throw new Error(`scan ${r.status}`);
  };
  const problemsFor = async (evidenceId: string) =>
    ((await call('GET', '/admin/resilience', admin)).json['problems'] as Json[]).filter(
      (p) => p['evidenceId'] === evidenceId,
    );
  const qr = async (id: string) => {
    for (let k = 0; k < 60; k++) {
      const q = await call('POST', `/evidence/${id}/qr`, meera, {});
      if (q.status === 200) return String(q.json['token']);
      await sleep(1000); // NOT_ON_LEDGER until the registration commits
    }
    throw new Error('item never reached the ledger');
  };
  const pub = async (token: string): Promise<Json> => {
    for (let k = 0; k < 3; k++) {
      const r = await call('GET', `/public/verify/${token}`);
      if (r.status !== 429) return r.json;
      console.log('    (public rate limit: waiting 61 s, not counted as detection delay)');
      rateWaitMs += 61_000;
      await sleep(61_000);
    }
    throw new Error('public verify stayed rate-limited');
  };

  // A. clean control
  console.log('\nA. clean control');
  const tokens = new Map<string, string>();
  const control: { detected: boolean; ms: number; falseAlarm: boolean }[] = [];
  for (const it of items) {
    const s = Date.now();
    const waitedBefore = rateWaitMs;
    const v = await verify(it.id);
    const tok = await qr(it.id);
    tokens.set(it.id, tok);
    const p = await pub(tok);
    const clean =
      v.json['integrity'] === 'VERIFIED' &&
      p['ledger']?.['state'] === 'CONFIRMED' &&
      p['sha256'] === sha(it.bytes);
    control.push({
      detected: false,
      ms: Date.now() - s - (rateWaitMs - waitedBefore),
      falseAlarm: !clean,
    });
  }
  record('A. clean control', 'POST /evidence/:id/verify + public verify (ledger)', control);
  await scan();
  const preexisting = new Set<string>();
  for (const it of items) if ((await problemsFor(it.id)).length) preexisting.add(it.id);
  check(
    preexisting.size === 0,
    `integrity scan reports no problem for the ${items.length} clean items`,
  );

  // B. modified file presented (verifier hashes the copy they were given and compares with the registered hash)
  console.log('\nB. modified file presented');
  const variants: [string, (b: Buffer) => Buffer][] = [
    [
      'bit flip',
      (b) => {
        const x = Buffer.from(b);
        const k = (b.length * 7919) % b.length;
        x[k] = (x[k] ?? 0) ^ 0x01;
        return x;
      },
    ],
    ['1 byte appended', (b) => Buffer.concat([b, Buffer.from([0x0a])])],
    ['1 byte cut', (b) => b.subarray(0, b.length - 1)],
  ];
  const presented: { detected: boolean; ms: number }[] = [];
  for (const it of items.slice(0, N)) {
    const s = Date.now();
    const waitedBefore = rateWaitMs;
    const p = await pub(tokens.get(it.id) ?? '');
    const ms = Date.now() - s - (rateWaitMs - waitedBefore);
    for (const [, mutate] of variants)
      presented.push({
        detected: p['ledger']?.['state'] === 'CONFIRMED' && sha(mutate(it.bytes)) !== p['sha256'],
        ms,
      });
  }
  record(
    'B. modified file presented',
    `${variants.map((v) => v[0]).join(', ')}; SHA-256 vs ledger`,
    presented,
  );

  // C. modified stored copy (both backends substituted, ledger untouched)
  console.log('\nC. modified stored copy');
  const tampered: { detected: boolean; ms: number }[] = [];
  let blocked = 0;
  let critical = 0;
  for (const it of items.slice(N, 2 * N)) {
    docker('exec', '-T', 'api', 'node', 'dist/scripts/sim-tamper.js', it.code);
    const s = Date.now();
    const v = await verify(it.id);
    const ms = Date.now() - s;
    tampered.push({ detected: v.json['integrity'] === 'MISMATCH', ms });
    if (
      (await call('GET', `/evidence/${it.id}/content`, meera)).json['code'] === 'INTEGRITY_MISMATCH'
    )
      blocked++;
  }
  const alerts = ((await call('GET', '/alerts?status=all&limit=200', admin)).json['items'] ??
    []) as Json[];
  for (const it of items.slice(N, 2 * N))
    if (
      alerts.some(
        (a) =>
          a['kind'] === 'INTEGRITY_MISMATCH' &&
          a['evidenceId'] === it.id &&
          a['severity'] === 'CRITICAL',
      )
    )
      critical++;
  record('C. modified stored copy', 'sim-tamper (IPFS + S3) → POST /evidence/:id/verify', tampered);
  check(blocked === N, `content blocked (409 INTEGRITY_MISMATCH) for ${blocked}/${N}`);
  check(critical === N, `CRITICAL integrity alert raised for ${critical}/${N}`);

  // D / E. missing and corrupt replica
  for (const [label, mode, state, slice] of [
    ['D. missing replica', 'missing', 'MISSING', items.slice(2 * N, 3 * N)],
    ['E. corrupt replica', 'corrupt', 'CORRUPT', items.slice(3 * N, 4 * N)],
  ] as const) {
    console.log(`\n${label}`);
    const t: { detected: boolean; ms: number }[] = [];
    for (const it of slice) {
      docker('exec', '-T', 'api', 'node', 'dist/scripts/sim-storage.js', mode, it.code);
      const s = Date.now();
      await scan();
      const p = await problemsFor(it.id);
      t.push({
        detected: p.length === 1 && p[0]?.['state'] === state && p[0]?.['backend'] === 'S3',
        ms: Date.now() - s,
      });
    }
    record(label, `sim-storage ${mode} → integrity scan reports ${state} (and nothing else)`, t);
  }

  // F. registered hash edited in the database
  console.log('\nF. DB record edited');
  const dbEdit: { detected: boolean; ms: number }[] = [];
  for (const it of items.slice(4 * N, 5 * N)) {
    const real = sha(it.bytes);
    const fake = sha(Buffer.concat([it.bytes, Buffer.from('x')]));
    sql(`UPDATE "Evidence" SET sha256 = '${fake}' WHERE id = '${it.id}'`);
    const s = Date.now();
    const waitedBefore = rateWaitMs;
    // 1. The QR already printed binds a hash prefix: it no longer matches the record.
    const old = await pub(tokens.get(it.id) ?? '');
    // 2. A QR issued after the edit carries the edited hash; the ledger still holds the registered one.
    const fresh = await pub(await qr(it.id));
    // 3. Re-hashing the stored copy no longer matches the edited record.
    const v = await verify(it.id);
    const ms = Date.now() - s - (rateWaitMs - waitedBefore);
    console.log(
      `    ${it.code}: old QR ${String(old['code'] ?? 'accepted')}, new QR ledger ${String(fresh['ledger']?.['state'])}, re-hash ${String(v.json['integrity'] ?? v.json['code'])}`,
    );
    dbEdit.push({
      detected:
        old['code'] === 'TOKEN_INVALID' &&
        fresh['ledger']?.['state'] === 'DIFFERS' &&
        v.json['integrity'] === 'MISMATCH',
      ms,
    });
    sql(`UPDATE "Evidence" SET sha256 = '${real}' WHERE id = '${it.id}'`); // fixture put back (MISMATCH stays recorded)
  }
  record(
    'F. DB record edited',
    'UPDATE "Evidence".sha256 → printed QR rejected + new QR shows ledger DIFFERS + re-hash MISMATCH',
    dbEdit,
  );

  // G. history edits refused
  console.log('\nG. history edits');
  const anyId = items[0]?.id ?? '';
  // Each WHERE matches at least one row (this case's own records), so a row-level guard would fire.
  const one = (table: string, col: string) =>
    `WHERE ${col} = (SELECT ${col} FROM "${table}" WHERE "evidenceId" = '${anyId}' LIMIT 1)`;
  const lastAudit = `WHERE seq = (SELECT max(seq) FROM "AuditEvent" WHERE "resourceId" = '${anyId}')`;
  const attempts: [string, string][] = [
    ['custody UPDATE', `UPDATE "CustodyEvent" SET reason = 'edited' ${one('CustodyEvent', 'id')}`],
    ['custody DELETE', `DELETE FROM "CustodyEvent" ${one('CustodyEvent', 'id')}`],
    ['custody TRUNCATE', 'TRUNCATE "CustodyEvent" CASCADE'],
    ['audit UPDATE', `UPDATE "AuditEvent" SET reason = 'edited' ${lastAudit}`],
    ['audit DELETE', `DELETE FROM "AuditEvent" ${lastAudit}`],
    ['audit TRUNCATE', 'TRUNCATE "AuditEvent" CASCADE'],
    [
      'integrity-check UPDATE',
      `UPDATE "IntegrityCheck" SET result = 'PASS' ${one('IntegrityCheck', 'id')}`,
    ],
    ['integrity-check DELETE', `DELETE FROM "IntegrityCheck" ${one('IntegrityCheck', 'id')}`],
  ];
  const refused: { detected: boolean; ms: number }[] = [];
  const refusedHow: string[] = [];
  for (const [label, stmt] of attempts) {
    const s = Date.now();
    const r = sqlRolledBack(stmt);
    refused.push({ detected: !r.ok, ms: Date.now() - s });
    refusedHow.push(`${label}: ${r.ok ? 'NOT refused (rolled back)' : 'refused'}`);
    console.log(`    ${label}: ${r.ok ? 'NOT refused' : `refused (${r.error})`}`);
  }
  record(
    'G. history edits',
    'UPDATE / DELETE / TRUNCATE as the app DB user, inside a rolled-back transaction',
    refused,
  );
  const chain = (await call('GET', '/audit/verify-chain', admin)).json;
  check(
    chain['valid'] === true,
    `audit hash chain valid after the attempts (${String(chain['checked'])} events)`,
  );

  // H. custody gaps
  console.log('\nH. custody gaps (rules R-CUST-GAP, R-CUST-ACK over generated histories)');
  const g = custodyGapEval();
  rows.push({
    condition: 'H. custody gaps',
    how: `R-CUST-GAP over ${g.cases} histories (ages ${g.ages.join(', ')} h vs the ${g.limitHours} h limit); R-CUST-ACK over 4`,
    trials: g.tp + g.fn,
    detected: g.tp,
    falseAlarms: g.fp,
    delaysMs: [],
  });
  check(
    g.fn === 0 && g.fp === 0,
    `gaps ${g.tp}/${g.tp + g.fn} detected, ${g.fp} false alarms in ${g.fp + g.tn} non-gaps`,
  );
  check(
    g.ackTp === 1 && g.ackTn === 3,
    `unacknowledged transfer flagged; accepted/rejected/cancelled ones not (${g.ackTp}/1, ${g.ackTn}/3)`,
  );

  const intervals = (await call('GET', '/admin/resilience', admin)).json['intervals'] as
    Json | undefined;
  const pct = (xs: number[], p: number) => {
    if (!xs.length) return null;
    const s = [...xs].sort((a, b) => a - b);
    return s[Math.min(s.length - 1, Math.ceil((p / 100) * s.length) - 1)] ?? null;
  };
  const out = {
    experiment: 'E5 integrity & custody correctness',
    ranAt: new Date().toISOString(),
    perCondition: N,
    case: c.json['code'],
    durationMs: Date.now() - t0,
    intervals,
    results: rows.map((r) => ({ ...r, p50Ms: pct(r.delaysMs, 50), p95Ms: pct(r.delaysMs, 95) })),
    custodyGap: g,
    historyEdits: refusedHow,
    auditChain: chain,
    failures,
  };
  mkdirSync('docs/evaluation', { recursive: true });
  writeFileSync('docs/evaluation/E5-integrity.json', `${JSON.stringify(out, null, 2)}\n`);
  const table = out.results
    .map(
      (r) =>
        `| ${r.condition} | ${r.how} | ${r.condition.startsWith('A.') ? '—' : `${r.detected}/${r.trials}`} | ${r.falseAlarms} | ${r.p50Ms ?? '—'} | ${r.p95Ms ?? '—'} |`,
    )
    .join('\n');
  writeFileSync(
    'docs/evaluation/E5-integrity.md',
    `# E5 Integrity & custody correctness (generated by \`make eval-E5\`)

Run ${out.ranAt} on the local stack, case ${String(out.case)} (${items.length} synthetic items, ${N} per storage
condition). Each fault is injected on its own; detection delay is injection → the response that reported it.

| Condition | How | Detected | False alarms | Delay p50 (ms) | Delay p95 (ms) |
|---|---|---|---|---|---|
${table}

**Detection rate: ${rows.filter((r) => !r.condition.startsWith('A.')).reduce((a, r) => a + r.detected, 0)}/${rows
      .filter((r) => !r.condition.startsWith('A.'))
      .reduce(
        (a, r) => a + r.trials,
        0,
      )}** (spec expects 100 %). ${failures === 0 ? 'All checks passed.' : `${failures} check(s) FAILED.`}

History edits (G): ${refusedHow.join('; ')}. Audit chain after the attempts: ${chain['valid'] ? 'valid' : 'BROKEN'}
(${String(chain['checked'])} events).

## Notes and limits

- Delays are for **on-demand** checks. With the schedulers alone, the worst case adds the scan interval
  (integrity every ${String(intervals?.['integritySeconds'] ?? '?')} s); a content read checks the copy it serves
  every time.
- D and E are detected by a full integrity scan that decrypts and re-hashes every live copy in the dev store, so
  their delay grows with the store (here every item the dev stack holds, not only this case's).
- B is the verifier's own check: whoever holds a copy hashes it and compares with the registered SHA-256 that the
  public verify endpoint reads from the ledger. It shows that bytes differ, not who changed them or how.
- F: editing the registered hash in the database is caught three ways. QR codes already issued stop verifying
  (they are signed over a hash prefix), a QR issued afterwards shows the ledger record DIFFERS, and re-hashing the
  stored copy gives MISMATCH. The fixture's hash is put back afterwards; the MISMATCH result stays in the
  append-only check history. Waits for the public endpoint's rate limit (30/min) are not counted as delay.
- G runs as the application's own database user inside transactions that are always rolled back, so a missing
  guard would show here without damaging the dev data. A database superuser can drop triggers; that is why
  custody and registration also live on the ledger.
- H uses the real rule code on generated histories, because live custody time cannot be backdated. Ages straddle
  the ${g.limitHours} h limit set in \`rules.yaml\` (a dev value, not a legal one).
- One machine, small synthetic files (32 KiB), dev stack. Not a measurement at production scale.
`,
  );
  console.log(`\nwrote docs/evaluation/E5-integrity.{json,md} (${out.durationMs} ms)`);
  if (failures) {
    console.error(`${failures} check(s) failed`);
    process.exit(1);
  }
  console.log('E5: all checks passed');
}

main().catch((e: unknown) => {
  console.error(String((e as Error).message).split('\n')[0]);
  process.exit(1);
});
