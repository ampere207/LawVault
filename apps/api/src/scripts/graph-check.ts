// P2.5 acceptance on the running stack (`make graph-check`, with `make ai-worker` running): re-scores the latest
// "Analysis check" case (run `make analysis-check` first), then reads the case graph through the API and checks
// that every edge is traceable (provenance + a pointer to where it came from) and that chains cite their links.
import { readFileSync } from 'node:fs';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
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

const POINTER: Record<string, string> = {
  IN_CASE: 'source',
  CAPTURED_BY: 'source',
  COLLECTED_BY: 'source',
  AT: 'source',
  MENTIONS: 'analysisRunId',
  DERIVED_FROM: 'analysisJobId',
  SAME_HASH: 'source',
  NEAR_DUPLICATE: 'source',
  TEMPORAL_NEAR: 'source',
  CORRELATED: 'suggestionId',
  PART_OF: 'source',
};

async function main() {
  console.log('LawVault P2.5 evidence-graph check (dev stack + host AI worker)\n');
  const token = await signIn('meera.investigator');
  const cases = await call('GET', '/cases?limit=100', token);
  const c = (cases.json['items'] as Json[]).find((x) =>
    String(x['title']).startsWith('Analysis check'),
  );
  if (!c) throw new Error('no "Analysis check" case: run make analysis-check first');
  const caseId = String(c['id']);
  const before = Date.now();
  check(
    (await call('POST', `/cases/${caseId}/correlations/run`, token)).status === 202,
    're-score queued',
  );
  let g: Json = {};
  for (let i = 0; i < 60; i++) {
    await sleep(1000);
    const r = await call('GET', `/cases/${caseId}/graph`, token);
    if (r.status === 200 && (r.json['nodes'] as Json[]).length > 0) {
      g = r.json;
      if (i > 3) break; // give the worker time to rewrite after the re-score
    }
  }
  const nodes = (g['nodes'] ?? []) as Json[];
  const edges = (g['edges'] ?? []) as Json[];
  console.log(`  (${nodes.length} nodes, ${edges.length} edges, ${Date.now() - before} ms)`);
  check(nodes.filter((n) => n['type'] === 'EVIDENCE').length >= 3, 'evidence nodes present');
  check(
    edges.length > 0 &&
      edges.every((e) => ['OBSERVED', 'ALGORITHMIC', 'HUMAN_CONFIRMED'].includes(e['provenance'])),
    'every edge has a provenance',
  );
  const untraceable = edges.filter((e) => {
    const key = POINTER[String(e['type'])];
    return !key || e['props'][key] === undefined;
  });
  check(
    untraceable.length === 0,
    `every edge points to its source (${untraceable.map((e) => e['type']).join(', ') || 'all traceable'})`,
  );
  const types = new Set(edges.map((e) => String(e['type'])));
  // Web uploads carry no device id or location, so CAPTURED_BY / AT only appear for mobile captures; the case
  // hub (IN_CASE) is left out of the read on purpose.
  for (const t of ['COLLECTED_BY', 'MENTIONS', 'DERIVED_FROM']) check(types.has(t), `${t} edges`);
  const sugg = await call('GET', `/cases/${caseId}/correlations?queue=uncertain&limit=200`, token);
  const ids = new Set((sugg.json['items'] as Json[]).map((s) => s['id']));
  const corr = edges.filter((e) => e['type'] === 'CORRELATED');
  check(
    corr.every((e) => ids.has(e['props']['suggestionId']) || e['provenance'] === 'HUMAN_CONFIRMED'),
    `${corr.length} CORRELATED edges each tied to a stored suggestion`,
  );
  const ofCase = await call('GET', `/cases/${caseId}/graph`, await signIn('ravi.officer'));
  check(ofCase.status === 403, 'field officer cannot read the case graph');
  console.log(`\n${failures === 0 ? '✓ P2.5 checks passed' : `✗ ${failures} check(s) failed`}`);
  process.exit(failures === 0 ? 0 : 1);
}

void main().catch((e: unknown) => {
  console.error(e);
  process.exit(1);
});
