// P4.1 acceptance (API side, spec §16): the copilot answers only from the caller's case. Sessions follow
// `copilot.query`; the scope token names one case and expires; every internal tool call re-checks the token, the
// case, the item and the user's current permission; the API strips any citation or action that points outside the
// case; question and answer text never reach the audit log. The AI orchestrator is replaced by a fake that calls
// the real tool endpoints with the token it was given (as the AI service does); pytest covers the orchestrator.
import { createHash, randomBytes } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it, vi } from 'vitest';
import type { CopilotRecord } from '../src/contracts/copilot';
import {
  OrchestratorClient,
  type OrchestratorRequest,
} from '../src/modules/copilot/orchestrator.client';
import { ScopeTokens } from '../src/modules/copilot/scope-token';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
let n = 0;
const SERVICE_TOKEN = 'svc-'.padEnd(40, 'x');
const PLATE = 'KA-09-AB-1234';

function call(who: string, method: 'GET' | 'POST' | 'DELETE', path: string, payload?: unknown) {
  return env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `cop-${Date.now()}-${n++}` } : {}),
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });
}

function tool(
  name: string,
  scope: string | null,
  body: Record<string, unknown>,
  svc = SERVICE_TOKEN,
) {
  return env.app.inject({
    method: 'POST',
    url: `/api/v1/internal/copilot/tools/${name}`,
    headers: {
      'x-lv-service-token': svc,
      ...(scope ? { authorization: `Bearer ${scope}` } : {}),
    },
    payload: body,
  });
}

async function upload(caseId: string, title: string, description: string) {
  const bytes = randomBytes(2048);
  const init = await call('meera.investigator', 'POST', `/cases/${caseId}/uploads`, {
    filename: 'item.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: createHash('sha256').update(bytes).digest('hex'),
    title,
    description,
  });
  expect(init.statusCode, init.body).toBe(201);
  const id = (init.json() as { id: string }).id;
  const p = await env.app.inject({
    method: 'PATCH',
    url: `/api/v1/uploads/tus/${id}`,
    headers: {
      authorization: `Bearer ${required(tokens['meera.investigator'], 'meera')}`,
      'tus-resumable': '1.0.0',
      'content-type': 'application/offset+octet-stream',
      'upload-offset': '0',
    },
    payload: bytes,
  });
  expect(p.statusCode, p.body).toBe(204);
  await env.app.get(IngestService).idle();
  await env.app.get(LedgerService).drain();
  const evidenceId = (
    (await call('meera.investigator', 'GET', `/uploads/${id}`)).json() as { evidenceId: string }
  ).evidenceId;
  return env.db.evidence.findUniqueOrThrow({ where: { id: evidenceId } });
}

const createCase = async (who: string, title: string) =>
  (
    await call(who, 'POST', '/cases', {
      title,
      policeStation: 'Mandi PS',
      offenceSections: ['BNS 303(2)'],
    })
  ).json() as { id: string; code: string };

/** SSE body → events. */
const events = (body: string) =>
  body
    .split('\n\n')
    .filter((b) => b.startsWith('data: '))
    .map(
      (b) =>
        JSON.parse(b.slice(6)) as {
          type: string;
          message?: { answer: { citations: Array<{ ref: string }>; [k: string]: unknown } };
        },
    );

/** Plays the AI service: retrieves through the real tool endpoints, cites what came back. */
async function fakeOrchestrator(req: OrchestratorRequest, onStatus: (s: 'GENERATING') => void) {
  const r = await tool('search_records', req.scopeToken, {
    caseId: req.caseId,
    query: req.question,
  });
  const records = (r.json() as { records: CopilotRecord[] }).records;
  onStatus('GENERATING');
  const ev = records.filter((x) => x.kind === 'EVIDENCE');
  return {
    type: 'answer' as const,
    tokens: { prompt: 10, completion: 5 },
    answer: {
      intent: 'QA' as const,
      segments: ev.length
        ? ev.map((x) => ({ text: x.label, truth: 'FACT' as const, citations: [x.ref] }))
        : [{ text: 'Not found in available records.', truth: 'FACT' as const, citations: [] }],
      citations: ev.map((x) => ({
        ref: x.ref,
        kind: 'EVIDENCE' as const,
        targetId: x.targetId,
        label: x.label,
      })),
      actions: [],
      notFound: ev.length === 0,
      legal: false,
      engine: 'EXTRACTIVE' as const,
      model: 'fake',
      external: false,
      dropped: 0,
      latencyMs: 3,
    },
  };
}

let caseA: { id: string; code: string };
let caseB: { id: string; code: string };
let evA: Awaited<ReturnType<typeof upload>>;
let evB: Awaited<ReturnType<typeof upload>>;
let sessionId = '';

beforeAll(async () => {
  process.env['AI_SERVICE_TOKEN'] = SERVICE_TOKEN;
  env = await startEnv();
  for (const u of [
    'meera.investigator',
    'arjun.analyst',
    'suresh.admin',
    'kavya.supervisor',
    'ravi.officer',
  ])
    tokens[u] = (await signIn(env, u)).accessToken;
  caseA = await createCase('meera.investigator', 'Toll plaza theft');
  caseB = await createCase('meera.investigator', 'Unrelated burglary');
  evA = await upload(caseA.id, 'Toll CCTV still', `Vehicle ${PLATE} crosses lane 3.`);
  evB = await upload(caseB.id, 'Other case photo', `Vehicle ${PLATE} parked at the market.`);
  vi.spyOn(env.app.get(OrchestratorClient), 'answer').mockImplementation(fakeOrchestrator);
}, 300_000);
afterAll(async () => {
  delete process.env['AI_SERVICE_TOKEN'];
  await env?.stop();
});

describe('copilot (P4.1)', () => {
  it('sessions follow copilot.query: case members only', async () => {
    for (const who of ['arjun.analyst', 'suresh.admin', 'kavya.supervisor', 'ravi.officer']) {
      const r = await call(who, 'POST', '/copilot/sessions', { caseId: caseA.id });
      expect(r.statusCode, who).toBe(403);
    }
    const ok = await call('meera.investigator', 'POST', '/copilot/sessions', {
      caseId: caseA.id,
    });
    expect(ok.statusCode, ok.body).toBe(201);
    expect(ok.json()).toMatchObject({ caseId: caseA.id, caseCode: caseA.code, messages: [] });
    sessionId = ok.json().id as string;
    // Someone else's conversation does not exist for you.
    expect(
      (await call('kavya.supervisor', 'GET', `/copilot/sessions/${sessionId}`)).statusCode,
    ).toBe(404);
  });

  it('answers from this case only, streams stages then the verified answer, audits metadata only', async () => {
    const question = `Which items mention ${PLATE}?`;
    const r = await call('meera.investigator', 'POST', `/copilot/sessions/${sessionId}/messages`, {
      question,
    });
    expect(r.statusCode, r.body).toBe(200);
    expect(r.headers['content-type']).toContain('text/event-stream');
    const ev = events(r.body);
    expect(ev.map((e) => e.type)).toEqual(['status', 'status', 'answer']);
    const msg = required(ev[2]?.message, 'answer message');
    expect(msg.answer.citations.map((c) => c.ref)).toEqual([evA.code]);
    expect(JSON.stringify(ev)).not.toContain(evB.code);

    const s = (await call('meera.investigator', 'GET', `/copilot/sessions/${sessionId}`)).json();
    expect(s.messages.map((m: { role: string }) => m.role)).toEqual(['USER', 'ASSISTANT']);
    const audit = await env.db.auditEvent.findMany({ where: { action: 'copilot.query' } });
    expect(audit.at(-1)).toMatchObject({ result: 'ALLOW', reason: 'INTENT_QA', caseId: caseA.id });
    expect(
      JSON.stringify(audit, (_k, v: unknown) => (typeof v === 'bigint' ? String(v) : v)),
    ).not.toContain(PLATE);
  });

  it('tool endpoints need the service token and a valid, unexpired scope token for the case', async () => {
    const scopes = env.app.get(ScopeTokens);
    const meera = await env.db.user.findUniqueOrThrow({
      where: { username: 'meera.investigator' },
    });
    const good = await scopes.mint({ sub: meera.id, cases: [caseA.id], sid: 's', mfa: true });
    expect((await tool('list_tasks', good, { caseId: caseA.id })).statusCode).toBe(200);
    expect(
      (await tool('list_tasks', good, { caseId: caseA.id }, 'wrong'.padEnd(40, 'y'))).statusCode,
    ).toBe(401);
    expect((await tool('list_tasks', null, { caseId: caseA.id })).json().code).toBe(
      'SCOPE_TOKEN_INVALID',
    );
    const [h, p, s] = good.split('.');
    const forged = Buffer.from(
      JSON.stringify({
        ...JSON.parse(Buffer.from(required(p, 'payload'), 'base64url').toString()),
        cases: [caseB.id],
      }),
    ).toString('base64url');
    expect((await tool('list_tasks', `${h}.${forged}.${s}`, { caseId: caseB.id })).statusCode).toBe(
      401,
    );
    // A token for case A cannot read case B, even for the same user (who is a member of B).
    const other = await tool('search_records', good, { caseId: caseB.id, query: PLATE });
    expect(other.statusCode).toBe(403);
    expect(other.json().code).toBe('SCOPE_CASE');
    // An item of another case looks like a missing one.
    const cross = await tool('get_evidence', good, { caseId: caseA.id, ref: evB.code });
    expect(cross.statusCode).toBe(404);
    const own = await tool('get_evidence', good, { caseId: caseA.id, ref: evA.code });
    expect(
      (own.json() as { records: CopilotRecord[] }).records.every((x) => x.caseId === caseA.id),
    ).toBe(true);
    // Expired.
    vi.useFakeTimers({ toFake: ['Date'] });
    vi.setSystemTime(Date.now() + 10 * 60_000);
    try {
      expect((await tool('list_tasks', good, { caseId: caseA.id })).json().code).toBe(
        'SCOPE_TOKEN_INVALID',
      );
    } finally {
      vi.useRealTimers();
    }
  });

  it('the API strips citations and actions that point outside the case', async () => {
    vi.mocked(env.app.get(OrchestratorClient).answer).mockImplementationOnce(async () => ({
      type: 'answer',
      tokens: { prompt: 1, completion: 1 },
      answer: {
        intent: 'QA',
        segments: [{ text: 'Seen at the market.', truth: 'FACT', citations: [evB.code] }],
        citations: [{ ref: evB.code, kind: 'EVIDENCE', targetId: evB.id, label: 'x' }],
        actions: [{ kind: 'OPEN_EVIDENCE', label: 'Open', evidenceId: evB.id, ref: evB.code }],
        notFound: false,
        legal: false,
        engine: 'OLLAMA',
        model: 'fake',
        external: false,
        dropped: 0,
        latencyMs: 1,
      },
    }));
    const r = await call('meera.investigator', 'POST', `/copilot/sessions/${sessionId}/messages`, {
      question: 'Where was the car seen?',
    });
    const answer = required(events(r.body).at(-1)?.message, 'answer message').answer;
    expect(answer).toMatchObject({ notFound: true, citations: [], actions: [] });
    expect(JSON.stringify(answer)).not.toContain(evB.code);
  });

  it('a member removed from the case loses the copilot at once, including live scope tokens', async () => {
    const kavya = await env.db.user.findUniqueOrThrow({ where: { username: 'kavya.supervisor' } });
    expect(
      (
        await call('meera.investigator', 'POST', `/cases/${caseA.id}/members`, {
          userId: kavya.id,
          caseRole: 'MEMBER',
        })
      ).statusCode,
    ).toBe(201);
    const s = await call('kavya.supervisor', 'POST', '/copilot/sessions', { caseId: caseA.id });
    expect(s.statusCode, s.body).toBe(201);
    const live = await env.app
      .get(ScopeTokens)
      .mint({ sub: kavya.id, cases: [caseA.id], sid: s.json().id, mfa: true });
    expect((await tool('list_tasks', live, { caseId: caseA.id })).statusCode).toBe(200);
    expect(
      (await call('meera.investigator', 'DELETE', `/cases/${caseA.id}/members/${kavya.id}`))
        .statusCode,
    ).toBe(204);
    expect((await tool('list_tasks', live, { caseId: caseA.id })).statusCode).toBe(403);
    const ask = await call(
      'kavya.supervisor',
      'POST',
      `/copilot/sessions/${s.json().id}/messages`,
      {
        question: 'Summary?',
      },
    );
    expect(ask.statusCode).toBe(403);
  });

  it('conversations are append-only', async () => {
    const m = await env.db.copilotMessage.findFirstOrThrow();
    await expect(
      env.db.copilotMessage.update({ where: { id: m.id }, data: { text: 'changed' } }),
    ).rejects.toThrow();
    await expect(env.db.copilotMessage.delete({ where: { id: m.id } })).rejects.toThrow();
  });
});
