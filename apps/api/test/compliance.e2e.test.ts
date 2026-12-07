// P3.4 acceptance: a completed search/seizure task with no audio-video recording shows the R-BNSS105 warning,
// and linking a video clears it. s.63 certificates: auto-filled, versioned append-only, never signed by the system.
import { createHash, randomBytes } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
let n = 0;

function call(who: string, method: 'GET' | 'POST' | 'PATCH', path: string, payload?: unknown) {
  return env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `compliance-${Date.now()}-${n++}` } : {}),
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });
}

async function upload(caseId: string, mimeType: string, filename: string) {
  const bytes = randomBytes(2048);
  const init = await call('meera.investigator', 'POST', `/cases/${caseId}/uploads`, {
    filename,
    mimeType,
    sizeBytes: bytes.length,
    sha256: createHash('sha256').update(bytes).digest('hex'),
    title: filename,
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
  return (
    (await call('meera.investigator', 'GET', `/uploads/${id}`)).json() as { evidenceId: string }
  ).evidenceId;
}

interface Result {
  ruleId: string;
  status: string;
  severity: string;
  findings: Array<{ taskIds: string[]; evidenceIds: string[] }>;
  legalRef: { citation: string; inCorpus: boolean } | null;
}
const rule = async (caseId: string, id: string) => {
  const r = await call('meera.investigator', 'GET', `/cases/${caseId}/compliance`);
  expect(r.statusCode, r.body).toBe(200);
  return (r.json().results as Result[]).find((x) => x.ruleId === id);
};

let caseId = '';
let photo = '';

beforeAll(async () => {
  env = await startEnv();
  for (const u of ['meera.investigator', 'arjun.analyst', 'ravi.officer'])
    tokens[u] = (await signIn(env, u)).accessToken;
  caseId = (
    await call('meera.investigator', 'POST', '/cases', {
      title: 'Godown search, Bannimantap',
      policeStation: 'Mandi PS',
      offenceSections: [],
    })
  ).json().id as string;
  photo = await upload(caseId, 'image/jpeg', 'seized-list.jpg');
}, 300_000);
afterAll(async () => env?.stop());

describe('compliance checker (P3.4)', () => {
  it('warns when a completed search/seizure task has no audio-video recording', async () => {
    const meera = (
      await env.db.user.findUniqueOrThrow({ where: { username: 'meera.investigator' } })
    ).id;
    const t = await call('meera.investigator', 'POST', `/cases/${caseId}/tasks`, {
      title: 'Search the godown',
      kind: 'SEARCH_SEIZURE',
      lat: 12.32,
      lon: 76.64,
      assigneeId: meera,
    });
    expect(t.statusCode, t.body).toBe(201);
    expect(t.json().kind).toBe('SEARCH_SEIZURE');
    const task = t.json().id as string;
    const done = await call('meera.investigator', 'POST', `/tasks/${task}/complete`, {
      evidenceIds: [photo],
    });
    expect(done.statusCode, done.body).toBe(200);

    const r = await rule(caseId, 'R-BNSS105');
    expect(r).toMatchObject({ status: 'FLAG', severity: 'WARN' });
    expect(r?.findings[0]?.taskIds).toEqual([task]);
    // No corpus is loaded in this test: the citation is reported as missing, never invented.
    expect(r?.legalRef).toMatchObject({ citation: 'BNSS §105', inCorpus: false });

    // A second search task, completed with a video, is not flagged.
    const video = await upload(caseId, 'video/mp4', 'search.mp4');
    const t2 = (
      await call('meera.investigator', 'POST', `/cases/${caseId}/tasks`, {
        title: 'Search the second shed',
        kind: 'SEARCH_SEIZURE',
        lat: 12.32,
        lon: 76.64,
        assigneeId: meera,
      })
    ).json().id as string;
    await call('meera.investigator', 'POST', `/tasks/${t2}/complete`, { evidenceIds: [video] });
    expect((await rule(caseId, 'R-BNSS105'))?.findings.map((f) => f.taskIds)).toEqual([[task]]);
    expect((await rule(caseId, 'R-BNSS176'))?.status).toBe('NOT_EVALUATED');
  });

  it('is visible only to the case team', async () => {
    expect((await call('arjun.analyst', 'GET', `/cases/${caseId}/compliance`)).statusCode).toBe(
      403,
    );
    expect((await call('ravi.officer', 'GET', `/cases/${caseId}/compliance`)).statusCode).toBe(403);
  });
});

describe('s.63 certificate (P3.4)', () => {
  it('auto-fills the hash, saves append-only versions, and needs every required field for FINAL', async () => {
    const c = (await call('meera.investigator', 'GET', `/evidence/${photo}/sec63/A`)).json();
    expect(c.canEdit).toBe(true);
    expect(c.template.sourceKey).toBe('bsa-2023');
    const ev = await env.db.evidence.findUniqueOrThrow({ where: { id: photo } });
    const field = (k: string) =>
      (c.fields as Array<{ key: string; suggested: unknown }>).find((f) => f.key === k);
    expect(field('hashValue')?.suggested).toMatchObject({ text: ev.sha256, ticks: null });
    expect(field('place')?.suggested).toBeNull();
    expect(c.latest).toBeNull();

    const text = { hashValue: ev.sha256, name: 'Meera' };
    const base = { text, ticks: { hashAlgorithms: ['SHA256'] } };
    const incomplete = await call('meera.investigator', 'POST', `/evidence/${photo}/sec63/A`, {
      fields: base,
      status: 'FINAL',
      baseVersion: 0,
    });
    expect(incomplete.statusCode).toBe(422);
    expect(incomplete.json().code).toBe('SEC63_INCOMPLETE');

    const draft = await call('meera.investigator', 'POST', `/evidence/${photo}/sec63/A`, {
      fields: base,
      status: 'DRAFT',
      baseVersion: 0,
    });
    expect(draft.statusCode, draft.body).toBe(201);
    expect(draft.json().latest).toMatchObject({ version: 1, status: 'DRAFT' });
    expect((await rule(caseId, 'R-BSA63-A'))?.findings.flatMap((f) => f.evidenceIds)).toContain(
      photo,
    );

    const stale = await call('meera.investigator', 'POST', `/evidence/${photo}/sec63/A`, {
      fields: base,
      status: 'DRAFT',
      baseVersion: 0,
    });
    expect(stale.statusCode).toBe(409);
    expect(stale.json().code).toBe('STALE_VERSION');

    const final = await call('meera.investigator', 'POST', `/evidence/${photo}/sec63/A`, {
      fields: {
        text: {
          ...text,
          relation: 'R. Rao',
          residence: 'Mandi PS, Mysuru',
          date: '08/12/2026',
          time: '14:30',
          place: 'Mysuru',
        },
        ticks: { hashAlgorithms: ['SHA256'], sources: ['Mobile'], control: ['Operated'] },
      },
      status: 'FINAL',
      baseVersion: 1,
    });
    expect(final.statusCode, final.body).toBe(201);
    expect(final.json().latest).toMatchObject({ version: 2, status: 'FINAL' });
    expect(final.json().latest.fields.ticks).toMatchObject({ control: ['Operated'] });
    expect(final.json().history.map((h: { version: number }) => h.version)).toEqual([2, 1]);
    expect((await rule(caseId, 'R-BSA63-A'))?.findings.flatMap((f) => f.evidenceIds)).not.toContain(
      photo,
    );

    // Saved versions cannot be rewritten, even directly in the database.
    await expect(
      env.db.$executeRawUnsafe(`UPDATE "Sec63Certificate" SET "status" = 'DRAFT'`),
    ).rejects.toThrow(/append-only/);
  });

  it('only the police case team fills Part A; an unshared FSL analyst fills neither part', async () => {
    const body = { fields: { text: {}, ticks: {} }, status: 'DRAFT', baseVersion: 0 };
    expect(
      (await call('arjun.analyst', 'POST', `/evidence/${photo}/sec63/A`, body)).statusCode,
    ).toBe(403);
    expect(
      (await call('arjun.analyst', 'POST', `/evidence/${photo}/sec63/B`, body)).statusCode,
    ).toBe(403);
    expect(
      (await call('meera.investigator', 'POST', `/evidence/${photo}/sec63/B`, body)).statusCode,
    ).toBe(403);
    expect((await call('arjun.analyst', 'GET', `/evidence/${photo}/sec63/A`)).statusCode).toBe(403);
    const view = (await call('meera.investigator', 'GET', `/evidence/${photo}/sec63/B`)).json();
    expect(view.canEdit).toBe(false);
  });
});
