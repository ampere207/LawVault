// P2.4 acceptance (API side): the worker reads a case's items, posts scored pairs; investigators see the
// suggested and "Help the model" queues, review them (audited, no optimistic state), and reviews become labels that a
// re-score never overwrites. The worker itself is faked here.
import { createHash, randomBytes } from 'node:crypto';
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
    filename: 'still.jpg',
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
        offenceSections: ['BNS 304'],
      })
    ).json() as { id: string }
  ).id;

const suggestion = (
  aId: string,
  bId: string,
  relation: string,
  p: number,
  uncertainty: number,
) => ({
  aId,
  bId,
  relation,
  confidence: p,
  probs: { DUPLICATE: 0, RELATED: 0.1, SUPPLEMENTARY: p, UNRELATED: 0.9 - p },
  uncertainty,
  reasons: [
    {
      feature: 'dt_s',
      text: 'Δt = 4 min',
      weight: 0.21,
      label: 'Δt = 4 min (+0.21 toward Supplementary)',
    },
  ],
  features: { dt_s: 240, dist_m: null },
});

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

describe('learned correlation (P2.4)', () => {
  it('stores suggestions, serves the queues, turns reviews into labels and never overwrites them', async () => {
    const caseId = await newCase('Hit and run, ring road');
    const a = await upload(caseId, 'Junction camera still');
    const b = await upload(caseId, 'Witness photo');
    const c = await upload(caseId, 'Officer photo');
    const other = await upload(await newCase('Unrelated case'), 'Elsewhere');

    // Worker side: items with metadata and extracted content; service token required.
    expect(
      (await internal('GET', `/internal/correlation/cases/${caseId}/items`, undefined, 'x'))
        .statusCode,
    ).toBe(401);
    const items = await internal('GET', `/internal/correlation/cases/${caseId}/items`);
    expect(items.statusCode, items.body).toBe(200);
    expect(
      (items.json() as { items: Array<{ id: string }> }).items.map((i) => i.id).sort(),
    ).toEqual([a, b, c].sort());

    // A pair from another case is refused.
    const bad = await internal('POST', `/internal/correlation/cases/${caseId}/suggestions`, {
      engine: 'xgboost-multiclass+isotonic',
      modelVersion: 'corr-test-1',
      suggestions: [suggestion(a, other, 'SUPPLEMENTARY', 0.7, 0.4)],
    });
    expect(bad.statusCode).toBe(400);

    const post = (version: string) =>
      internal('POST', `/internal/correlation/cases/${caseId}/suggestions`, {
        engine: 'xgboost-multiclass+isotonic',
        modelVersion: version,
        suggestions: [
          suggestion(b, a, 'SUPPLEMENTARY', 0.72, 0.3), // unordered on purpose: stored as (min, max)
          suggestion(a, c, 'UNRELATED', 0.2, 0.9),
        ],
      });
    const stored = await post('corr-test-1');
    expect(stored.statusCode, stored.body).toBe(200);
    expect(stored.json()).toEqual({ written: 2, skippedReviewed: 0 });

    // User side: a field officer cannot review correlations; the investigator sees both queues.
    expect((await call('ravi.officer', 'GET', `/cases/${caseId}/correlations`)).statusCode).toBe(
      403,
    );
    const sug = await call('meera.investigator', 'GET', `/cases/${caseId}/correlations`);
    expect(sug.statusCode, sug.body).toBe(200);
    const list = sug.json() as {
      items: Array<{
        id: string;
        relation: string;
        a: { id: string; code: string };
        b: { id: string };
        reasons: unknown[];
      }>;
      counts: Record<string, number>;
      modelVersion: string;
    };
    expect(list.counts).toEqual({ suggested: 1, uncertain: 2, reviewed: 0 });
    expect(list.modelVersion).toBe('corr-test-1');
    const s = required(list.items[0], 'suggestion');
    expect(s.relation).toBe('SUPPLEMENTARY');
    expect([s.a.id, s.b.id]).toEqual([a, b].sort());
    expect(s.reasons).toHaveLength(1);
    const unc = (
      await call('meera.investigator', 'GET', `/cases/${caseId}/correlations?queue=uncertain`)
    ).json() as {
      items: Array<{ relation: string; uncertainty: number }>;
    };
    expect(unc.items.map((i) => i.relation)).toEqual(['UNRELATED', 'SUPPLEMENTARY']); // most uncertain first

    // Review: validation, then CONFIRM becomes the suggested label.
    const invalid = await call('meera.investigator', 'POST', `/correlations/${s.id}/review`, {
      decision: 'CONFIRM',
      correctedRelation: 'RELATED',
    });
    expect(invalid.statusCode).toBe(400);
    const confirmed = await call('meera.investigator', 'POST', `/correlations/${s.id}/review`, {
      decision: 'CONFIRM',
      note: 'Same white car in both',
    });
    expect(confirmed.statusCode, confirmed.body).toBe(200);
    expect(confirmed.json()).toMatchObject({
      status: 'CONFIRMED',
      reviewLabel: 'SUPPLEMENTARY',
      reviewNote: 'Same white car in both',
      reviewedBy: expect.any(String),
    });
    const audit = await env.db.auditEvent.findFirst({
      where: { action: 'correlation.review', resourceId: s.id },
    });
    expect(audit?.reason).toBe('CONFIRMED as SUPPLEMENTARY');

    // A re-score does not overwrite the human decision.
    expect((await post('corr-test-2')).json()).toEqual({ written: 1, skippedReviewed: 1 });
    const row = await env.db.correlationSuggestion.findUniqueOrThrow({ where: { id: s.id } });
    expect(row).toMatchObject({ status: 'CONFIRMED', modelVersion: 'corr-test-1' });

    // REJECT with a corrected relation; INCONCLUSIVE carries no label.
    const uncertainId = (
      await env.db.correlationSuggestion.findFirstOrThrow({
        where: { caseId, status: 'SUGGESTED' },
      })
    ).id;
    const rejected = await call(
      'meera.investigator',
      'POST',
      `/correlations/${uncertainId}/review`,
      {
        decision: 'REJECT',
        correctedRelation: 'SUPPLEMENTARY',
      },
    );
    expect(rejected.json()).toMatchObject({ status: 'REJECTED', reviewLabel: 'SUPPLEMENTARY' });

    const labels = (await internal('GET', '/internal/correlation/labels')).json() as {
      labels: Array<{ id: string; label: string; features: Record<string, unknown> }>;
    };
    expect(labels.labels.filter((l) => [s.id, uncertainId].includes(l.id))).toHaveLength(2);
    expect(labels.labels.find((l) => l.id === s.id)?.features).toEqual({ dt_s: 240, dist_m: null });

    const reviewed = (
      await call('meera.investigator', 'GET', `/cases/${caseId}/correlations?queue=reviewed`)
    ).json() as {
      counts: Record<string, number>;
    };
    expect(reviewed.counts).toEqual({ suggested: 0, uncertain: 0, reviewed: 2 });

    // Re-score request: a `correlate` message on the jobs stream.
    const rescore = await call('meera.investigator', 'POST', `/cases/${caseId}/correlations/run`);
    expect(rescore.statusCode, rescore.body).toBe(202);
    const msgs = await env.app.get(RedisService).xrange('lv.jobs', '-', '+');
    expect(
      msgs.some(
        ([, f]) =>
          f[0] === 'correlate' &&
          (JSON.parse(f[1] ?? '{}') as { caseId: string }).caseId === caseId,
      ),
    ).toBe(true);
  });
});
