// P3.3: hash-checked ingest, hybrid search, exact citations, old→new mapping and suggestions that only cite
// stored sections. Uses a SYNTHETIC fixture Act (not law); real statutes come only from registered official files.
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { IngestRefused, ingestRegistry, type RegistryEntry } from '../src/modules/legal/ingest';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
const DIR = join(__dirname, 'fixtures/legal');
const sha = (f: string) =>
  createHash('sha256')
    .update(readFileSync(join(DIR, f)))
    .digest('hex');
const noPdf = () => {
  throw new Error('no PDFs in this test');
};

const entries = (): RegistryEntry[] => [
  {
    key: 'test-act',
    kind: 'act',
    act: 'TEST',
    title: 'LawVault Test Act, 2026 (synthetic)',
    url: 'https://example.invalid/test-act',
    retrievedAt: new Date('2026-12-07'),
    file: 'test-act.txt',
    sha256: sha('test-act.txt'),
    versionNote: 'synthetic fixture',
  },
  {
    key: 'test-mapping',
    kind: 'mapping',
    title: 'Synthetic correspondence table',
    url: 'https://example.invalid/test-mapping',
    retrievedAt: new Date('2026-12-07'),
    file: 'test-mapping.csv',
    sha256: sha('test-mapping.csv'),
    versionNote: 'synthetic fixture',
  },
];

function call(who: string, method: 'GET' | 'POST', path: string, payload?: unknown) {
  return env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: { authorization: `Bearer ${required(tokens[who], who)}` },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });
}

beforeAll(async () => {
  env = await startEnv();
  for (const u of ['meera.investigator', 'arjun.analyst'])
    tokens[u] = (await signIn(env, u)).accessToken;
}, 300_000);
afterAll(async () => env?.stop());

describe('legal corpus (P3.3)', () => {
  it('says the corpus is empty before anything is ingested', async () => {
    const r = await call('meera.investigator', 'GET', '/legal/search?q=locker');
    expect(r.json()).toEqual({ items: [], corpusEmpty: true });
  });

  it('refuses a file whose hash differs from the registry, writing nothing', async () => {
    const bad = entries().map((e, i) => (i === 0 ? { ...e, sha256: '0'.repeat(64) } : e));
    await expect(ingestRegistry(env.db, bad, DIR, noPdf)).rejects.toBeInstanceOf(IngestRefused);
    expect(await env.db.legalSource.count()).toBe(0);
  });

  it('ingests registered files once; a re-run changes nothing', async () => {
    const first = await ingestRegistry(env.db, entries(), DIR, noPdf);
    expect(first.map((r) => [r.key, r.status, r.count])).toEqual([
      ['test-act', 'ingested', 7],
      ['test-mapping', 'ingested', 2],
    ]);
    const again = await ingestRegistry(env.db, entries(), DIR, noPdf);
    expect(again.every((r) => r.status === 'unchanged')).toBe(true);
    // After a parser change, --reparse rebuilds the rows from the same file under the same source record.
    const sourcesBefore = await env.db.legalSource.findMany({ orderBy: { key: 'asc' } });
    const re = await ingestRegistry(env.db, entries(), DIR, noPdf, { reparse: true });
    expect(re.map((r) => [r.key, r.status, r.count])).toEqual([
      ['test-act', 'reparsed', 7],
      ['test-mapping', 'reparsed', 2],
    ]);
    expect(await env.db.legalSource.findMany({ orderBy: { key: 'asc' } })).toEqual(sourcesBefore);
    expect(await env.db.legalSection.count({ where: { current: true } })).toBe(7);
    expect(await env.db.sectionMapping.count({ where: { current: true } })).toBe(2);
    const src = (await call('meera.investigator', 'GET', '/legal/sources')).json();
    expect(src.items).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          key: 'test-act',
          sectionCount: 7,
          fileSha256: sha('test-act.txt'),
        }),
        expect.objectContaining({ key: 'test-mapping', sectionCount: 0 }),
      ]),
    );
    expect(src.mappingCount).toBe(2);
  });

  it('finds sections by words and by exact citation, with source and quoted excerpt', async () => {
    const r = await call(
      'meera.investigator',
      'GET',
      '/legal/search?q=breaks+the+tape+of+a+sealed+locker+without+an+order',
    );
    const hits = r.json().items as Array<{
      citation: string;
      excerpt: string;
      matchedTerms: string[];
    }>;
    expect(hits.slice(0, 3).map((h) => h.citation)).toContain('TEST §4(1)');
    expect(hits[0]?.excerpt).toContain('⟦');
    expect(hits[0]?.matchedTerms.length).toBeGreaterThan(0);

    const exact = (await call('meera.investigator', 'GET', '/legal/search?q=TEST+4(2)')).json();
    expect(exact.items[0]).toMatchObject({
      citation: 'TEST §4(2)',
      title: 'Tampering with a sealed locker',
      source: { sourceKey: 'test-act', versionNote: 'synthetic fixture' },
    });

    const s = (await call('meera.investigator', 'GET', '/legal/sections/TEST/4')).json();
    expect(s.parts.map((p: { subsection: string }) => p.subsection)).toEqual(['1', '2', '3']);
    expect(s.mapsFrom).toEqual([
      { act: 'TESTOLD', section: '10', note: 'synthetic fixture, not law' },
    ]);
    expect((await call('meera.investigator', 'GET', '/legal/sections/TEST/5')).statusCode).toBe(
      404,
    );
  });

  it('maps a legacy section and says when the target is not ingested', async () => {
    const m = (await call('meera.investigator', 'GET', '/legal/map?old=TESTOLD-10')).json();
    expect(m.targets).toEqual([
      expect.objectContaining({ citation: 'TEST §4', title: 'Tampering with a sealed locker' }),
    ]);
    const missing = (await call('meera.investigator', 'GET', '/legal/map?old=TESTOLD-11')).json();
    expect(missing.targets[0]).toMatchObject({ citation: 'TEST §99', title: null });
  });

  it('suggests only stored sections, for case members only, flagged as a suggestion', async () => {
    const c = (
      await env.app.inject({
        method: 'POST',
        url: '/api/v1/cases',
        headers: {
          authorization: `Bearer ${required(tokens['meera.investigator'], 'meera')}`,
          'idempotency-key': `legal-${Date.now()}`,
        },
        payload: {
          title: 'Store room locker opened',
          description: 'The tape on a sealed locker was replaced to hide that it had been opened.',
          policeStation: 'Test PS',
          offenceSections: [],
        },
      })
    ).json() as { id: string };
    const r = await call('meera.investigator', 'POST', `/cases/${c.id}/legal/suggest`, {
      acts: ['TEST'],
    });
    expect(r.statusCode, r.body).toBe(200);
    const s = r.json();
    expect(s.notice).toMatch(/^Suggestion for review/);
    expect(s.droppedUncited).toBe(0);
    expect((s.items as Array<{ citation: string }>).slice(0, 3).map((i) => i.citation)).toContain(
      'TEST §4(2)',
    );
    for (const it of s.items as Array<{ act: string; section: string }>)
      expect(
        await env.db.legalSection.count({
          where: { act: it.act, section: it.section, current: true },
        }),
      ).toBeGreaterThan(0);
    expect(
      (await call('arjun.analyst', 'POST', `/cases/${c.id}/legal/suggest`, {})).statusCode,
    ).toBe(403);
  });
});
