// P2.6 acceptance (API side): the worker posts screening findings for a job; reviewers see them flagged for review
// with model and version, dismiss / escalate / confirm them with a note (audited); a re-run replaces only OPEN
// flags; registration is never blocked. The worker itself is faked here.
import { createHash, randomBytes } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import { required, signIn, startEnv, type TestEnv } from './support/env';

const TOKEN = randomBytes(32).toString('hex');
let env: TestEnv;
const tokens: Record<string, string> = {};
const api = (path: string) => `/api/v1${path}`;
const sha = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');
let n = 0;

const call = (who: string, method: 'GET' | 'POST' | 'PATCH', path: string, payload?: unknown) =>
  env.app.inject({
    method,
    url: api(path),
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `k-${Date.now()}-${n++}` } : {}),
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });

const internal = (method: 'GET' | 'POST', path: string, payload?: unknown, token = TOKEN) =>
  env.app.inject({
    method,
    url: api(path),
    headers: { 'x-lv-service-token': token },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });

async function upload(caseId: string, title: string) {
  const bytes = randomBytes(5_000);
  const init = await call('meera.investigator', 'POST', `/cases/${caseId}/uploads`, {
    filename: 'receipt.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title,
  });
  expect(init.statusCode, init.body).toBe(201);
  const s = init.json() as { id: string };
  const p = await env.app.inject({
    method: 'PATCH',
    url: api(`/uploads/tus/${s.id}`),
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
  return (
    (await call('meera.investigator', 'GET', `/uploads/${s.id}`)).json() as { evidenceId: string }
  ).evidenceId;
}

const newCase = async (title: string) =>
  (
    (
      await call('meera.investigator', 'POST', '/cases', {
        title,
        policeStation: 'Cubbon Park PS',
        offenceSections: ['BNS 318'],
      })
    ).json() as { id: string }
  ).id;

const finding = (rule: string, kind: string, score: number) => ({
  kind,
  rule,
  score,
  summary: `${rule} flagged`,
  details: { deltaSeconds: 7200 },
  limitations: 'Metadata is often wrong for innocent reasons.',
  modelVersion: 'tamper-rules-1',
});

interface View {
  id: string;
  kind: string;
  rule: string;
  status: string;
  modelVersion: string;
  engine: string;
  evidence: { id: string } | null;
  reviewedBy: string | null;
}

beforeAll(async () => {
  process.env['AI_SERVICE_TOKEN'] = TOKEN;
  env = await startEnv();
  for (const u of ['meera.investigator', 'ravi.officer'])
    tokens[u] = (await signIn(env, u)).accessToken;
}, 300_000);
afterAll(async () => {
  delete process.env['AI_SERVICE_TOKEN'];
  await env?.stop();
});

describe('tamper screening (P2.6)', () => {
  it('stores flags per job, serves them for review and keeps reviewed flags on re-runs', async () => {
    const caseId = await newCase('Forged receipt complaint');
    const evidenceId = await upload(caseId, 'Receipt photo');
    const job = await env.db.analysisJob.findFirstOrThrow({ where: { evidenceId } });

    // The start payload carries the claims the rules compare with embedded metadata.
    const start = await internal('POST', `/internal/analysis/jobs/${job.id}/start`);
    expect(start.statusCode, start.body).toBe(201);
    const claims = (start.json() as { evidence: Record<string, unknown> }).evidence;
    expect(typeof claims['receivedAt']).toBe('string');
    expect(Object.keys(claims)).toEqual(
      expect.arrayContaining(['capturedAt', 'capturedAtSource', 'lat', 'lon', 'locationSource']),
    );

    const path = `/internal/analysis/jobs/${job.id}/anomalies`;
    const post = (findings: unknown[], token = TOKEN) =>
      internal('POST', path, { engine: 'lawvault-tamper', findings }, token);
    expect((await post([], 'x')).statusCode).toBe(401);
    const first = await post([
      finding('exif-time-vs-claim', 'METADATA_INCONSISTENT', 0.4),
      finding('editing-software', 'METADATA_INCONSISTENT', 0.5),
      finding('ela-region', 'ELA_SUSPECT', 0.85),
    ]);
    expect(first.statusCode, first.body).toBe(200);
    expect(first.json()).toEqual({ open: 3 });
    // Insider-access flags never come from the content worker.
    expect((await post([finding('x', 'INSIDER_ACCESS', 0.9)])).statusCode).toBe(400);

    // Registration is never blocked: the evidence status is untouched by flags.
    const before = await env.db.evidence.findUniqueOrThrow({ where: { id: evidenceId } });
    expect(before.status).not.toBe('DISPOSED');

    const list = await call('meera.investigator', 'GET', `/cases/${caseId}/anomalies`);
    expect(list.statusCode, list.body).toBe(200);
    const l = list.json() as { items: View[]; counts: { open: number; reviewed: number } };
    expect(l.counts).toEqual({ open: 3, reviewed: 0 });
    expect(l.items[0]).toEqual(
      expect.objectContaining({
        rule: 'ela-region',
        modelVersion: 'tamper-rules-1',
        engine: 'lawvault-tamper',
        status: 'OPEN',
        evidence: expect.objectContaining({ id: evidenceId }) as unknown,
      }),
    );
    const byRule = new Map(l.items.map((i) => [i.rule, i]));
    const id = (rule: string) => required(byRule.get(rule), rule).id;

    // Users outside the case cannot see flags.
    expect((await call('ravi.officer', 'GET', `/cases/${caseId}/anomalies`)).statusCode).toBe(403);

    // A note is required; dismissed flags are final; escalated ones stay open for an expert.
    const review = (rule: string, body: unknown) =>
      call('meera.investigator', 'POST', `/anomalies/${id(rule)}/review`, body);
    expect((await review('editing-software', { decision: 'DISMISS' })).statusCode).toBe(400);
    const dis = await review('editing-software', {
      decision: 'DISMISS',
      note: 'Complainant cropped it in the gallery app before sending.',
    });
    expect(dis.statusCode, dis.body).toBe(200);
    expect((dis.json() as View).status).toBe('DISMISSED');
    expect((dis.json() as View).reviewedBy).toEqual(expect.any(String));
    expect(
      (await review('editing-software', { decision: 'CONFIRM', note: 'second try' })).statusCode,
    ).toBe(409);
    const esc = await review('ela-region', {
      decision: 'ESCALATE',
      note: 'Send to the FSL image examiner.',
    });
    expect((esc.json() as View).status).toBe('ESCALATED');

    // Re-run: the time flag is gone, the dismissed and escalated flags are kept, a new flag appears.
    const again = await post([
      finding('editing-software', 'METADATA_INCONSISTENT', 0.5),
      finding('container-vs-extension', 'FORMAT_CHANGE', 0.6),
    ]);
    expect(again.json()).toEqual({ open: 2 });
    const all = (
      await call(
        'meera.investigator',
        'GET',
        `/cases/${caseId}/anomalies?status=all&evidenceId=${evidenceId}`,
      )
    ).json() as { items: View[] };
    expect(Object.fromEntries(all.items.map((i) => [i.rule, i.status]))).toEqual({
      'editing-software': 'DISMISSED',
      'ela-region': 'ESCALATED',
      'container-vs-extension': 'OPEN',
    });

    const audit = await env.db.auditEvent.findMany({
      where: { action: { in: ['anomaly.review', 'anomaly.flag'] }, caseId },
    });
    expect(audit.filter((a) => a.action === 'anomaly.review')).toHaveLength(2);
    expect(audit.filter((a) => a.action === 'anomaly.flag').length).toBeGreaterThanOrEqual(2);
  });
});
