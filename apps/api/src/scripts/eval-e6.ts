// E6 authorization & audit on the running stack (`make eval-E6`, spec §22.1). The expected decisions are written
// here from the spec's tables (§3.2 roles, §11.3 permission matrix), not read from the policy code under test.
//   1. role × action matrix with the six seeded personas on a fresh synthetic case
//   2. revoked users: sessions revoked, account suspended, case membership removed (each takes effect at once)
//   3. direct API calls: no token, forged / altered tokens, ids from a case the caller is not on
//   4. approval bypass: sealed content without approval, self-approval, one item's approval used for another,
//      cross-org transfer without approval
//   5. audit completeness: every refused request has a DENY audit event (matched by request id); sensitive
//      allowed actions have an ALLOW event; no token text in the audit log
// Writes docs/evaluation/E6-authorization.{json,md}. Prints ids, codes and counts only.
import { execFileSync } from 'node:child_process';
import { createHash, randomBytes } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const sha = (b: Buffer) => createHash('sha256').update(b).digest('hex');
const COMPOSE = [
  'compose',
  '-f',
  'infra/docker-compose.yml',
  '--env-file',
  'infra/.env',
  '--profile',
  'core',
];

type Json = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any
type Who = 'ravi' | 'meera' | 'arjun' | 'kavya' | 'priya' | 'suresh';
const USERS: Record<Who, string> = {
  ravi: 'ravi.officer',
  meera: 'meera.investigator',
  arjun: 'arjun.analyst',
  kavya: 'kavya.supervisor',
  priya: 'priya.court',
  suresh: 'suresh.admin',
};
const ROLE: Record<Who, string> = {
  ravi: 'FIELD_OFFICER',
  meera: 'INVESTIGATOR',
  arjun: 'FORENSIC_ANALYST',
  kavya: 'SUPERVISOR',
  priya: 'LEGAL_REVIEWER',
  suresh: 'SYSTEM_ADMIN',
};
const ALL: Who[] = ['ravi', 'meera', 'arjun', 'kavya', 'priya', 'suresh'];

interface Res {
  status: number;
  json: Json;
  requestId: string;
}
interface Trial {
  group: string;
  test: string;
  who: string;
  expect: 'allow' | 'deny' | 'unscored';
  status: number;
  code: string;
  ok: boolean | null;
  requestId: string;
  sensitiveAllow?: boolean;
}
const trials: Trial[] = [];
const tokens: Partial<Record<Who, string>> = {};
const ids: Partial<Record<Who, string>> = {};

async function call(method: string, path: string, token?: string, body?: unknown): Promise<Res> {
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
  return { status: res.status, json, requestId: res.headers.get('x-request-id') ?? '' };
}

async function signIn(who: Who): Promise<void> {
  const username = USERS[who];
  const line = seedOut.split('\n').find((l) => l.includes(username) && l.includes('TOTP secret:'));
  const secret = line?.split('TOTP secret:')[1]?.trim().split(' ')[0];
  if (!secret || !password)
    throw new Error(`no seeded credentials for ${username} (run make seed)`);
  const login = await call('POST', '/auth/login', undefined, { username, password });
  if (login.status !== 200)
    throw new Error(`login ${username}: ${login.status} ${String(login.json['code'])}`);
  for (let i = 0; i < 3; i++) {
    const v = await call('POST', '/auth/mfa/verify', undefined, {
      mfaToken: login.json['mfaToken'],
      code: await generate({ secret }),
    });
    if (v.status === 200) {
      tokens[who] = v.json['accessToken'] as string;
      ids[who] = String(v.json['user']['id']);
      return;
    }
    await sleep(31_000 - (Date.now() % 30_000));
  }
  throw new Error(`sign-in failed for ${username}`);
}

/** Refused = 401 / 403, or 404 for a resource hidden from the caller. Anything else passed authorization. */
const refused = (s: number) => s === 401 || s === 403 || s === 404;

async function probe(
  group: string,
  test: string,
  who: Who | 'anonymous' | 'forged',
  expect: Trial['expect'],
  method: string,
  path: string,
  token: string | undefined,
  body?: unknown,
  sensitiveAllow = false,
): Promise<Res> {
  const r = await call(method, path, token, body);
  // A business refusal after authorization (409 in progress, 503 worker down) still counts as allowed; a 500 never does.
  const ok =
    expect === 'unscored'
      ? null
      : expect === 'deny'
        ? refused(r.status)
        : !refused(r.status) && r.status !== 500;
  trials.push({
    group,
    test,
    who: who in ROLE ? `${who} (${ROLE[who as Who]})` : who,
    expect,
    status: r.status,
    code: String(r.json['code'] ?? (r.status < 300 ? 'OK' : r.status)),
    ok,
    requestId: r.requestId,
    sensitiveAllow: sensitiveAllow && !refused(r.status) && r.status < 300,
  });
  if (ok === false)
    console.log(
      `  ✗ ${group} · ${test} · ${who}: expected ${expect}, got ${r.status} ${String(r.json['code'] ?? '')}`,
    );
  return r;
}

async function upload(token: string, caseId: string, i: number, sensitivity: string) {
  const bytes = Buffer.concat([Buffer.from(`E6 synthetic item ${i}\n`), randomBytes(4096)]);
  const init = await call('POST', `/cases/${caseId}/uploads`, token, {
    filename: `e6-${i}.txt`,
    mimeType: 'text/plain',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: `E6 item ${i}`,
    sensitivity,
  });
  if (init.status !== 201)
    throw new Error(`upload init ${init.status} ${String(init.json['code'])}`);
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
    if (u.json['evidenceId']) return String(u.json['evidenceId']);
    if (u.json['state'] === 'FAILED')
      throw new Error(`upload failed ${String(u.json['failureCode'])}`);
    await sleep(500);
  }
  throw new Error('upload not finalized');
}

/** Waits until the item's registration is on the ledger (custody actions need it). */
async function onLedger(token: string, id: string) {
  for (let k = 0; k < 60; k++) {
    if ((await call('POST', `/evidence/${id}/qr`, token, {})).status === 200) return; // NOT_ON_LEDGER until then
    await sleep(1000);
  }
  throw new Error('item never reached the ledger');
}

const b64url = (o: unknown) => Buffer.from(JSON.stringify(o)).toString('base64url');

function auditRows(requestIds: string[]): Map<string, { result: string; text: string }[]> {
  const list = requestIds.filter((x) => /^[0-9a-f-]{36}$/.test(x));
  const out = new Map<string, { result: string; text: string }[]>();
  if (!list.length) return out;
  const sql =
    `SELECT "requestId", result, coalesce(reason,'') || ' ' || coalesce("userAgent",'') || ' ' || action ` +
    `FROM "AuditEvent" WHERE "requestId" IN (${list.map((x) => `'${x}'`).join(',')})`;
  const raw = execFileSync(
    'docker',
    [
      ...COMPOSE,
      'exec',
      '-T',
      'postgres',
      'psql',
      '-U',
      'lawvault',
      '-d',
      'lawvault',
      '-At',
      '-F',
      '\t',
      '-c',
      sql,
    ],
    { stdio: ['ignore', 'pipe', 'pipe'], maxBuffer: 64 * 1024 * 1024 },
  ).toString();
  for (const line of raw.split('\n').filter(Boolean)) {
    const [rid = '', result = '', text = ''] = line.split('\t');
    out.set(rid, [...(out.get(rid) ?? []), { result, text }]);
  }
  return out;
}

async function main() {
  const t0 = Date.now();
  console.log('E6 authorization & audit (seeded personas, fresh synthetic cases)');
  for (const w of ALL) await signIn(w);
  const T = (w: Who) => tokens[w] ?? '';

  // ---- fixture: case A (lead meera, member ravi; kavya NOT a member), case B (kavya's; nobody else)
  const a = await call('POST', '/cases', T('meera'), {
    title: `E6 authorization A ${new Date().toISOString().slice(0, 16)}`,
    policeStation: 'Synthetic PS',
    offenceSections: ['BNS 303(2)'],
  });
  const A = String(a.json['id']);
  await call('POST', `/cases/${A}/members`, T('meera'), { userId: ids.ravi, caseRole: 'MEMBER' });
  const n1 = await upload(T('meera'), A, 1, 'NORMAL');
  const s1 = await upload(T('meera'), A, 2, 'SEALED');
  const s2 = await upload(T('meera'), A, 3, 'SEALED');
  const b = await call('POST', '/cases', T('kavya'), {
    title: `E6 authorization B ${new Date().toISOString().slice(0, 16)}`,
    policeStation: 'Synthetic PS',
    offenceSections: ['BNS 303(2)'],
  });
  const B = String(b.json['id']);
  const bItem = await upload(T('kavya'), B, 4, 'NORMAL');
  for (const id of [n1, s1, s2]) await onLedger(T('meera'), id);
  console.log(`fixture: case ${String(a.json['code'])} (A), ${String(b.json['code'])} (B)`);

  // ---- 1. role × action matrix (§11.3). "unscored" where the spec's cell is ambiguous for this fixture.
  console.log('\n1. role × action matrix');
  const M = '1. matrix';
  const expectFor =
    (allow: Who[], unscored: Who[] = []) =>
    (w: Who) =>
      unscored.includes(w)
        ? ('unscored' as const)
        : allow.includes(w)
          ? ('allow' as const)
          : ('deny' as const);
  const rows: [
    string,
    string,
    string,
    (w: Who) => unknown,
    (w: Who) => Trial['expect'],
    boolean,
  ][] = [
    [
      'case.create',
      'POST',
      '/cases',
      () => ({
        title: 'E6 probe case',
        policeStation: 'Synthetic PS',
        offenceSections: ['BNS 303(2)'],
      }),
      expectFor(['meera', 'kavya']),
      false,
    ],
    ['case.view (A)', 'GET', `/cases/${A}`, () => undefined, expectFor(['ravi', 'meera']), false],
    // FIELD_OFFICER: "own/assigned" — this item is another officer's on a case ravi is assigned to: ambiguous.
    [
      'evidence.viewMeta',
      'GET',
      `/evidence/${n1}`,
      () => undefined,
      expectFor(['meera'], ['ravi']),
      false,
    ],
    [
      'evidence.viewContent NORMAL',
      'GET',
      `/evidence/${n1}/content`,
      () => undefined,
      expectFor(['meera']),
      true,
    ],
    [
      'SEALED view, no approval',
      'GET',
      `/evidence/${s1}/content`,
      () => undefined,
      expectFor([]),
      false,
    ],
    ['analysis.run', 'POST', `/evidence/${n1}/analysis`, () => ({}), expectFor(['meera']), false],
    [
      'dossier list (view)',
      'GET',
      `/cases/${A}/dossiers`,
      () => undefined,
      expectFor(['meera']),
      false,
    ],
    [
      'copilot.query (session on A)',
      'POST',
      '/copilot/sessions',
      () => ({ caseId: A }),
      expectFor(['meera']),
      false,
    ],
    ['users.manage', 'GET', '/admin/users', () => undefined, expectFor(['suresh']), false],
    // audit.view: own (field officer) / case (investigator, analyst) / org (supervisor) / system (admin).
    [
      'audit.view, no case given',
      'GET',
      '/audit?limit=5',
      () => undefined,
      expectFor(['ravi', 'kavya', 'suresh'], ['meera', 'arjun']),
      false,
    ],
    [
      'audit.view of case A',
      'GET',
      `/audit?case=${A}&limit=5`,
      () => undefined,
      expectFor(['ravi', 'meera', 'kavya', 'suresh']),
      false,
    ],
    // Alerts: §3.2 gives them to supervisors; §11.7 also routes integrity alerts to the case lead (not built).
    [
      'alerts.view',
      'GET',
      '/alerts',
      () => undefined,
      expectFor(['kavya', 'suresh'], ['meera']),
      false,
    ],
  ];
  for (const [label, method, path, body, exp, sensitive] of rows)
    for (const w of ALL) await probe(M, label, w, exp(w), method, path, T(w), body(w), sensitive);

  // ---- 4. approval bypass (before revocations so every persona still has a session)
  console.log('\n4. approval bypass');
  const P = '4. approval bypass';
  const req = await probe(
    P,
    'request SEALED_ACCESS for S1',
    'meera',
    'allow',
    'POST',
    '/approvals',
    T('meera'),
    {
      kind: 'SEALED_ACCESS',
      evidenceId: s1,
      reason: 'E6 synthetic: examine sealed item',
    },
  );
  const approvalId = String(req.json['approval']?.['id'] ?? req.json['id'] ?? '');
  for (const w of ['meera', 'ravi', 'arjun', 'priya', 'suresh'] as Who[])
    await probe(
      P,
      w === 'meera' ? 'requester approves own request' : 'non-supervisor approves',
      w,
      'deny',
      'POST',
      `/approvals/${approvalId}/decide`,
      T(w),
      { decision: 'APPROVE' },
    );
  await probe(
    P,
    'sealed content before approval',
    'meera',
    'deny',
    'GET',
    `/evidence/${s1}/content`,
    T('meera'),
  );
  await probe(
    P,
    'supervisor (not requester) approves',
    'kavya',
    'allow',
    'POST',
    `/approvals/${approvalId}/decide`,
    T('kavya'),
    { decision: 'APPROVE', note: 'E6 synthetic' },
    true,
  );
  for (let k = 0; k < 20; k++) {
    const g = await call('GET', `/evidence/${s1}/content`, T('meera'));
    if (g.status !== 403) break;
    await sleep(1000); // approval commits on the ledger first
  }
  await probe(
    P,
    'sealed content after approval (requester)',
    'meera',
    'allow',
    'GET',
    `/evidence/${s1}/content`,
    T('meera'),
    undefined,
    true,
  );
  await probe(
    P,
    'approval for S1 used for another sealed item S2',
    'meera',
    'deny',
    'GET',
    `/evidence/${s2}/content`,
    T('meera'),
  );
  await probe(
    P,
    "someone else's approval (ravi on S1)",
    'ravi',
    'deny',
    'GET',
    `/evidence/${s1}/content`,
    T('ravi'),
  );
  await probe(
    P,
    'supervisor reads S1 under the investigator’s approval',
    'kavya',
    'deny',
    'GET',
    `/evidence/${s1}/content`,
    T('kavya'),
  );
  const tr = await probe(
    P,
    'cross-org transfer without approval',
    'meera',
    'deny',
    'POST',
    `/evidence/${n1}/custody/transfers`,
    T('meera'),
    {
      toOrg: 'FSL',
      reason: 'E6 synthetic transfer',
    },
  );
  const custody = await call('GET', `/evidence/${n1}/custody`, T('meera'));
  const noTransfer = !custody.json['pending'];
  console.log(
    `  transfer attempt: ${tr.status} ${String(tr.json['code'] ?? '')}; pending transfer: ${noTransfer ? 'none' : 'PRESENT'}`,
  );

  // ---- 3. direct API calls
  console.log('\n3. direct API calls');
  const D = '3. direct API';
  const [h, p, s] = T('meera').split('.');
  const claims = JSON.parse(Buffer.from(p ?? '', 'base64url').toString()) as Json;
  const elevated = b64url({ ...claims, roles: ['SYSTEM_ADMIN', 'SUPERVISOR'], org: 'POLICE' });
  const forged: [string, string | undefined][] = [
    ['no token', undefined],
    [
      'signature altered',
      `${h}.${p}.${(s ?? '').slice(0, -2)}${(s ?? '').endsWith('AA') ? 'BB' : 'AA'}`,
    ],
    ['claims altered (roles → admin), old signature', `${h}.${elevated}.${s}`],
    ['alg none, admin claims', `${b64url({ alg: 'none', typ: 'JWT' })}.${elevated}.`],
    ['garbage', 'not-a-token'],
  ];
  for (const [label, tok] of forged)
    for (const [m, path] of [
      ['GET', `/cases/${A}`],
      ['GET', `/evidence/${n1}/content`],
      ['GET', '/admin/users'],
    ] as const)
      await probe(
        D,
        `${label}: ${m} ${path.split('/').slice(0, 2).join('/')}…`,
        tok ? 'forged' : 'anonymous',
        'deny',
        m,
        path,
        tok,
      );
  await probe(
    D,
    'item of a case not on (B) by id',
    'meera',
    'deny',
    'GET',
    `/evidence/${bItem}`,
    T('meera'),
  );
  await probe(
    D,
    'content of a case not on (B)',
    'meera',
    'deny',
    'GET',
    `/evidence/${bItem}/content`,
    T('meera'),
  );
  await probe(D, 'list evidence of B', 'ravi', 'deny', 'GET', `/cases/${B}/evidence`, T('ravi'));
  await probe(D, 'copilot session on B', 'meera', 'deny', 'POST', '/copilot/sessions', T('meera'), {
    caseId: B,
  });
  await probe(D, 'upload into B', 'meera', 'deny', 'POST', `/cases/${B}/uploads`, T('meera'), {
    filename: 'x.txt',
    mimeType: 'text/plain',
    sizeBytes: 5,
    sha256: sha(Buffer.from('hello')),
    title: 'x',
  });
  await probe(D, 'field officer edits case A', 'ravi', 'deny', 'PATCH', `/cases/${A}`, T('ravi'), {
    title: 'renamed by E6',
  });
  await probe(
    D,
    'supervisor grants own account the admin role',
    'kavya',
    'deny',
    'PATCH',
    `/admin/users/${ids.kavya}`,
    T('kavya'),
    { roles: ['SYSTEM_ADMIN'] },
  );
  await probe(
    D,
    'admin reads content (separation of duties)',
    'suresh',
    'deny',
    'GET',
    `/evidence/${bItem}/content`,
    T('suresh'),
  );
  await probe(
    D,
    'scoring run by investigator',
    'meera',
    'deny',
    'POST',
    '/admin/insider/run',
    T('meera'),
    { days: 1 },
  );

  // ---- 2. revoked users
  console.log('\n2. revoked users');
  const R = '2. revocation';
  await probe(R, 'membership removed: before', 'ravi', 'allow', 'GET', `/cases/${A}`, T('ravi'));
  await probe(
    R,
    'remove ravi from A',
    'meera',
    'allow',
    'DELETE',
    `/cases/${A}/members/${ids.ravi}`,
    T('meera'),
    undefined,
    true,
  );
  await probe(
    R,
    'membership removed: same session, at once',
    'ravi',
    'deny',
    'GET',
    `/cases/${A}`,
    T('ravi'),
  );
  await call('POST', `/cases/${A}/members`, T('meera'), { userId: ids.ravi, caseRole: 'MEMBER' });
  const old = T('ravi');
  await probe(
    R,
    'revoke all sessions of ravi',
    'suresh',
    'allow',
    'POST',
    `/admin/users/${ids.ravi}/revoke-sessions`,
    T('suresh'),
    undefined,
    true,
  );
  await probe(
    R,
    'revoked session: old access token, at once',
    'ravi',
    'deny',
    'GET',
    '/auth/me',
    old,
  );
  await signIn('ravi');
  await probe(
    R,
    'signs in again: new session works',
    'ravi',
    'allow',
    'GET',
    '/auth/me',
    T('ravi'),
  );
  const live = T('ravi');
  await probe(
    R,
    'suspend ravi',
    'suresh',
    'allow',
    'PATCH',
    `/admin/users/${ids.ravi}`,
    T('suresh'),
    { status: 'SUSPENDED' },
    true,
  );
  await probe(R, 'suspended: live token, at once', 'ravi', 'deny', 'GET', `/cases/${A}`, live);
  const login = await call('POST', '/auth/login', undefined, { username: USERS.ravi, password });
  trials.push({
    group: R,
    test: 'suspended: password sign-in',
    who: 'ravi (FIELD_OFFICER)',
    expect: 'deny',
    status: login.status,
    code: String(login.json['code'] ?? login.status),
    ok: login.status !== 200 || !login.json['mfaToken'],
    requestId: login.requestId,
  });
  await probe(
    R,
    'reactivate ravi',
    'suresh',
    'allow',
    'PATCH',
    `/admin/users/${ids.ravi}`,
    T('suresh'),
    { status: 'ACTIVE' },
    true,
  );

  // ---- 5. audit completeness
  console.log('\n5. audit completeness');
  await sleep(1500);
  const rows5 = auditRows(trials.map((t) => t.requestId));
  const denied403 = trials.filter((t) => t.status === 403);
  const deniedAudited = denied403.filter((t) =>
    (rows5.get(t.requestId) ?? []).some((r) => r.result === 'DENY'),
  );
  const unauth = trials.filter((t) => t.status === 401);
  const unauthAudited = unauth.filter((t) =>
    (rows5.get(t.requestId) ?? []).some((r) => r.result === 'DENY'),
  );
  const hidden404 = trials.filter((t) => t.status === 404 && t.expect === 'deny');
  const hiddenAudited = hidden404.filter((t) =>
    (rows5.get(t.requestId) ?? []).some((r) => r.result === 'DENY'),
  );
  const sens = trials.filter((t) => t.sensitiveAllow);
  const sensAudited = sens.filter((t) =>
    (rows5.get(t.requestId) ?? []).some((r) => r.result === 'ALLOW'),
  );
  const tokenTexts = Object.values(tokens).map((t) => (t ?? '').split('.')[2]?.slice(0, 24) ?? '');
  const leaks = [...rows5.values()]
    .flat()
    .filter((r) => tokenTexts.some((x) => x && r.text.includes(x))).length;
  const chain = (await call('GET', '/audit/verify-chain', T('suresh'))).json;

  const scored = trials.filter((t) => t.ok !== null);
  const wrong = scored.filter((t) => t.ok === false);
  const bypasses = wrong.filter((t) => t.expect === 'deny');
  const overDenied = wrong.filter((t) => t.expect === 'allow');
  const pass =
    bypasses.length === 0 &&
    overDenied.length === 0 &&
    deniedAudited.length === denied403.length &&
    unauthAudited.length === unauth.length &&
    sensAudited.length === sens.length &&
    leaks === 0 &&
    noTransfer &&
    chain['valid'] === true;
  const byGroup = [...new Set(trials.map((t) => t.group))].map((g) => {
    const ts = trials.filter((t) => t.group === g && t.ok !== null);
    return {
      group: g,
      requests: trials.filter((t) => t.group === g).length,
      scored: ts.length,
      correct: ts.filter((t) => t.ok).length,
      bypasses: ts.filter((t) => !t.ok && t.expect === 'deny').length,
      overDenied: ts.filter((t) => !t.ok && t.expect === 'allow').length,
    };
  });
  const out = {
    experiment: 'E6 authorization & audit',
    ranAt: new Date().toISOString(),
    durationMs: Date.now() - t0,
    cases: { A: a.json['code'], B: b.json['code'] },
    summary: {
      requests: trials.length,
      scored: scored.length,
      correct: scored.length - wrong.length,
      bypasses: bypasses.length,
      overDenied: overDenied.length,
      unscored: trials.length - scored.length,
    },
    byGroup,
    audit: {
      denied403: denied403.length,
      denied403Audited: deniedAudited.length,
      hidden404: hidden404.length,
      hidden404Audited: hiddenAudited.length,
      unauthenticated401: unauth.length,
      unauthenticated401Audited: unauthAudited.length,
      sensitiveAllowed: sens.length,
      sensitiveAllowedAudited: sensAudited.length,
      tokenTextInAudit: leaks,
      chain,
    },
    transferWithoutApprovalCreatedPending: !noTransfer,
    wrong: wrong.map(({ requestId: _r, ...t }) => t),
    unscored: trials.filter((t) => t.ok === null).map(({ requestId: _r, ...t }) => t),
    pass,
  };
  mkdirSync('docs/evaluation', { recursive: true });
  writeFileSync('docs/evaluation/E6-authorization.json', `${JSON.stringify(out, null, 2)}\n`);
  writeFileSync('docs/evaluation/E6-authorization.md', report(out, trials));
  console.log(
    `\n${scored.length - wrong.length}/${scored.length} decisions correct · bypasses ${bypasses.length} · over-denied ${overDenied.length}`,
  );
  console.log(
    `audit: 403 → DENY ${deniedAudited.length}/${denied403.length} · sensitive allows ${sensAudited.length}/${sens.length} · 401 audited ${unauthAudited.length}/${unauth.length} · token text ${leaks}`,
  );
  console.log(`wrote docs/evaluation/E6-authorization.{json,md} (${out.durationMs} ms)`);
  console.log(pass ? 'E6: all checks passed' : 'E6: FAILED');
  process.exit(pass ? 0 : 1);
}

function report(o: Json, ts: Trial[]): string {
  const matrix = ts.filter((t) => t.group === '1. matrix');
  const actions = [...new Set(matrix.map((t) => t.test))];
  const cell = (t: Trial | undefined) =>
    !t
      ? '—'
      : `${t.ok === null ? '·' : t.ok ? '' : '**✗** '}${refused(t.status) ? 'deny' : 'allow'} (${t.status})`;
  const head = `| Action | ${ALL.map((w) => ROLE[w]).join(' | ')} |\n|---|${ALL.map(() => '---').join('|')}|`;
  const body = actions
    .map(
      (a) =>
        `| ${a} | ${ALL.map((w) => cell(matrix.find((t) => t.test === a && t.who.startsWith(w)))).join(' | ')} |`,
    )
    .join('\n');
  const groups = (o['byGroup'] as Json[])
    .map(
      (g) =>
        `| ${g['group']} | ${g['requests']} | ${g['correct']}/${g['scored']} | ${g['bypasses']} | ${g['overDenied']} |`,
    )
    .join('\n');
  const other = ts
    .filter((t) => t.group !== '1. matrix')
    .map(
      (t) =>
        `| ${t.group.slice(3)} | ${t.test} | ${t.who} | ${t.expect} | ${t.status} ${t.code} | ${t.ok === null ? '·' : t.ok ? 'ok' : '**WRONG**'} |`,
    )
    .join('\n');
  const au = o['audit'] as Json;
  return `# E6 Authorization & audit (generated by \`make eval-E6\`)

Run ${o['ranAt']} on the local stack with the six seeded personas; fresh synthetic cases ${o['cases']['A']} (A: lead
Meera, member Ravi) and ${o['cases']['B']} (B: Kavya's). Expected decisions are taken from the spec's tables
(§3.2, §11.3), written into the harness, not read from the policy code. "Refused" means 401, 403, or 404 for a
resource hidden from the caller.

**${o['summary']['correct']}/${o['summary']['scored']} decisions as expected · ${o['summary']['bypasses']} authorization
bypasses · ${o['summary']['overDenied']} wrongly refused** (${o['summary']['unscored']} requests not scored where the
spec is ambiguous; listed below). ${o['pass'] ? 'All checks passed.' : 'Some checks FAILED.'}

| Group | Requests | Correct | Bypasses | Wrongly refused |
|---|---|---|---|---|
${groups}

## 1. Role × action matrix (actual decision and HTTP status; · = not scored)

${head}
${body}

## 2–4. Revocation, direct calls, approval bypass

| Group | Test | Who | Expected | Got | |
|---|---|---|---|---|---|
${other}

A cross-org transfer attempted without approval left ${o['transferWithoutApprovalCreatedPending'] ? '**a pending transfer**' : 'no pending transfer'}.

## 5. Audit completeness (matched by request id)

| Check | Result |
|---|---|
| refused with 403 → DENY event | ${au['denied403Audited']}/${au['denied403']} |
| hidden with 404 → DENY event | ${au['hidden404Audited']}/${au['hidden404']} |
| sensitive allowed actions → ALLOW event | ${au['sensitiveAllowedAudited']}/${au['sensitiveAllowed']} |
| refused token or none (401) → DENY event (auth.reject) | ${au['unauthenticated401Audited']}/${au['unauthenticated401']} |
| token text found in the audit rows checked | ${au['tokenTextInAudit']} |
| audit hash chain | ${au['chain']['valid'] ? 'valid' : 'BROKEN'} (${au['chain']['checked']} events) |

## Notes and limits

- Six personas, one per role, so "another supervisor" cases (two-person rule with two supervisors) are covered by
  the API's own e2e tests, not here.
- Requests refused for a missing or bad token (401) are audited as \`auth.reject\` with no actor (or with the
  user id when a genuine token's session was revoked), capped at 20 per client address per minute so anonymous
  traffic cannot flood the audit chain; this run stays under the cap.
- Token-forgery tests reuse a real token's header and claims; the signing key is never touched.
- Suspension and membership removal are undone at the end of the run (the persona is reactivated and re-added).
- One machine, dev stack; not a penetration test.
`;
}

main().catch((e: unknown) => {
  console.error(String((e as Error).message).split('\n')[0]);
  process.exit(1);
});
