// P2.3 acceptance (API side): an upload queues content analysis; the worker reads the verified original through a
// signed link, posts a derivative (stored encrypted, registered on the ledger under its parent) and a provenance run;
// the original's hash is unchanged and every derivative has lineage. The worker itself is faked here.
import { createHash, randomBytes } from 'node:crypto';
import canonicalize from 'canonicalize';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { RedisService } from '../src/infra/redis.service';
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

const internal = (
  method: 'GET' | 'POST',
  path: string,
  opts: { payload?: unknown; headers?: Record<string, string>; token?: string | null } = {},
) =>
  env.app.inject({
    method,
    url: api(path),
    headers: {
      ...(opts.token === null ? {} : { 'x-lv-service-token': opts.token ?? TOKEN }),
      ...opts.headers,
    },
    ...(opts.payload === undefined ? {} : { payload: opts.payload as Buffer }),
  });

async function uploadPhoto(caseId: string, bytes: Buffer) {
  const init = await call('meera.investigator', 'POST', `/cases/${caseId}/uploads`, {
    filename: 'gate.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: 'Gate camera still',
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
  const done = (await call('meera.investigator', 'GET', `/uploads/${s.id}`)).json() as {
    evidenceId: string;
  };
  return done.evidenceId;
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

describe('content analysis (P2.3)', () => {
  it('queues, serves verified content, stores a derivative with lineage and records provenance', async () => {
    const c = (
      await call('meera.investigator', 'POST', '/cases', {
        title: 'Chain snatching, MG Road',
        policeStation: 'Cubbon Park PS',
        offenceSections: ['BNS 304'],
      })
    ).json() as { id: string; code: string };
    const original = randomBytes(30_000);
    const evidenceId = await uploadPhoto(c.id, original);

    // Queued on upload: a job row and a stream message.
    const job = await env.db.analysisJob.findFirstOrThrow({ where: { evidenceId } });
    expect(job.status).toBe('QUEUED');
    const msgs = await env.app.get(RedisService).xrange('lv.jobs', '-', '+');
    const queued = msgs.map(
      ([, f]) => JSON.parse(f[1] ?? '{}') as { jobId: string; evidenceIds: string[] },
    );
    expect(queued).toContainEqual(
      expect.objectContaining({ jobId: job.id, evidenceIds: [evidenceId] }),
    );

    // Internal endpoints need the service token.
    expect(
      (await internal('POST', `/internal/analysis/jobs/${job.id}/start`, { token: null }))
        .statusCode,
    ).toBe(401);
    expect(
      (await internal('POST', `/internal/analysis/jobs/${job.id}/start`, { token: 'x'.repeat(64) }))
        .statusCode,
    ).toBe(401);
    const start = await internal('POST', `/internal/analysis/jobs/${job.id}/start`);
    expect(start.statusCode, start.body).toBe(201);
    const s = start.json() as {
      contentPath: string;
      evidence: { sha256: string; mediaType: string };
    };
    expect(s.evidence).toMatchObject({ sha256: sha(original), mediaType: 'IMAGE' });

    // Signed link: exact bytes; a forged signature is refused.
    const content = await internal('GET', s.contentPath);
    expect(content.statusCode).toBe(200);
    expect(sha(content.rawPayload)).toBe(sha(original));
    const forged = s.contentPath.replace(/sig=[0-9a-f]+/, `sig=${'0'.repeat(64)}`);
    expect((await internal('GET', forged)).statusCode).toBe(403);

    // Derivative: hash checked, idempotent on (job, name).
    const heat = Buffer.from('\x89PNG fake heatmap bytes');
    const q = (h: string) =>
      `/internal/analysis/jobs/${job.id}/derivatives?pipeline=ela&name=ela-heatmap.png&mimeType=image/png&label=ELA%20heatmap&sha256=${h}`;
    const octet = { 'content-type': 'application/octet-stream' };
    expect(
      (await internal('POST', q('0'.repeat(64)), { payload: heat, headers: octet })).statusCode,
    ).toBe(422);
    const d1 = await internal('POST', q(sha(heat)), { payload: heat, headers: octet });
    expect(d1.statusCode, d1.body).toBe(201);
    const d2 = await internal('POST', q(sha(heat)), { payload: heat, headers: octet });
    const der = d1.json() as { id: string; code: string };
    expect(d2.json()).toEqual(der);
    const ev = await env.db.evidence.findUniqueOrThrow({ where: { id: evidenceId } });
    expect(der.code).toBe(`${ev.code}-D01`);

    // Provenance: config hash must be the JCS hash; inputs must include the original; replay is idempotent.
    const config = { quality: 90, amplify: 'max-to-255' };
    const extracted = [
      { kind: 'ELA', content: { maxDiff: 12 }, derivativeName: 'ela-heatmap.png' },
    ];
    const run = {
      pipeline: 'ela',
      tool: 'pillow',
      toolVersion: '12.0.0',
      config,
      configSha256: sha(canonicalize(config) ?? ''),
      inputSha256: [sha(original)],
      outputSha256: [sha(heat), sha(canonicalize(extracted) ?? '')],
      startedAt: new Date().toISOString(),
      finishedAt: new Date().toISOString(),
      host: 'test-worker',
      status: 'SUCCEEDED',
      warnings: [],
      limitations: 'Screening signal only.',
      extracted,
    };
    const bad = await internal('POST', `/internal/analysis/jobs/${job.id}/runs`, {
      payload: { ...run, configSha256: '1'.repeat(64) },
    });
    expect(bad.statusCode).toBe(422);
    const r1 = await internal('POST', `/internal/analysis/jobs/${job.id}/runs`, { payload: run });
    expect(r1.statusCode, r1.body).toBe(201);
    const r2 = await internal('POST', `/internal/analysis/jobs/${job.id}/runs`, { payload: run });
    expect(r2.json()).toMatchObject({ replay: true });
    const fin = await internal('POST', `/internal/analysis/jobs/${job.id}/finish`, {
      payload: { status: 'SUCCEEDED' },
    });
    expect(fin.statusCode).toBe(201);
    await env.app.get(LedgerService).drain();

    // The derivative is evidence of its own: encrypted, DERIVED, on the ledger under its parent.
    const d = await env.db.evidence.findUniqueOrThrow({ where: { id: der.id } });
    expect(d).toMatchObject({ kind: 'DERIVATIVE', source: 'DERIVED', parentId: evidenceId });
    expect(d.registeredTxId).toBeTruthy();
    expect(await env.db.storageObject.count({ where: { evidenceId: der.id } })).toBe(2);

    // User view: original unchanged, extracted content cites the derivative, list shows originals only.
    const view = await call('meera.investigator', 'GET', `/evidence/${evidenceId}/analysis`);
    expect(view.statusCode, view.body).toBe(200);
    const a = view.json() as {
      originalSha256: string;
      jobs: Array<{ status: string }>;
      runs: Array<{ inputSha256: string[]; configJson: string }>;
      extracted: Array<{ kind: string; derivativeCode: string | null }>;
      derivatives: Array<{ code: string; onLedger: boolean; sha256: string }>;
    };
    expect(a.originalSha256).toBe(sha(original));
    expect((await env.db.evidence.findUniqueOrThrow({ where: { id: evidenceId } })).sha256).toBe(
      sha(original),
    );
    expect(a.jobs[0]?.status).toBe('SUCCEEDED');
    expect(a.runs).toHaveLength(1);
    expect(a.runs[0]?.inputSha256).toEqual([sha(original)]);
    expect(JSON.parse(a.runs[0]?.configJson ?? '{}')).toEqual(config);
    expect(a.extracted).toEqual([
      expect.objectContaining({ kind: 'ELA', derivativeCode: der.code }),
    ]);
    expect(a.derivatives).toEqual([
      expect.objectContaining({ code: der.code, onLedger: true, sha256: sha(heat) }),
    ]);
    const list = (await call('meera.investigator', 'GET', `/cases/${c.id}/evidence`)).json() as {
      items: Array<{ id: string }>;
    };
    expect(list.items.map((i) => i.id)).toEqual([evidenceId]);

    // A field officer who did not capture it cannot read extracted content.
    expect((await call('ravi.officer', 'GET', `/evidence/${evidenceId}/analysis`)).statusCode).toBe(
      403,
    );

    // Re-run: a new job; a second request while it is queued is refused.
    const again = await call('meera.investigator', 'POST', `/evidence/${evidenceId}/analysis`);
    expect(again.statusCode, again.body).toBe(202);
    const busy = await call('meera.investigator', 'POST', `/evidence/${evidenceId}/analysis`);
    expect(busy.json()).toMatchObject({ code: 'ANALYSIS_IN_PROGRESS' });
  });
});
