import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { problems } from '../../common/problem';
import type { LegalSearchQuery, LegalSuggestRequest } from '../../contracts/legal';
import { Prisma, type LegalSource, type PrismaClient } from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, type Meta } from '../cases/case-access.service';
import { parseCitation } from './parse';

export const SUGGESTION_NOTICE =
  'Suggestion for review — verify with qualified counsel. Ranked by text match against the stored official text; ' +
  'it does not decide whether a section applies.';

/** Rank-fusion constant (reciprocal rank fusion, k = 60 as commonly used). */
const RRF_K = 60;
const HEADLINE =
  'StartSel=⟦, StopSel=⟧, MaxWords=35, MinWords=12, ShortWord=3, MaxFragments=2, FragmentDelimiter=" … "';

interface Row {
  id: string;
  act: string;
  section: string;
  subsection: string | null;
  title: string;
  chapter: string | null;
  sourceId: string;
  score: number;
  excerpt: string;
}

export const citationOf = (act: string, section: string, subsection?: string | null) =>
  `${act} §${section}${subsection ? `(${subsection})` : ''}`;

const terms = (excerpt: string) => [
  ...new Set([...excerpt.matchAll(/⟦([^⟧]+)⟧/g)].map((m) => (m[1] ?? '').toLowerCase())),
];

/**
 * Retrieval over the ingested official text (spec §14). Hybrid: exact citation lookup, Postgres full-text rank
 * and title trigram similarity, fused by reciprocal rank. (The spec's bge-m3 vector leg is not wired yet: no
 * embedding model is pinned in models/registry.yaml.) Every cited section is re-checked against the stored corpus.
 */
@Injectable()
export class LegalService {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
    private readonly access: CaseAccess,
  ) {}

  async sources() {
    const [items, counts, mappingCount] = await Promise.all([
      this.db.legalSource.findMany({ where: { current: true }, orderBy: { act: 'asc' } }),
      this.db.legalSection.groupBy({ by: ['sourceId'], _count: true, where: { current: true } }),
      this.db.sectionMapping.count({ where: { current: true } }),
    ]);
    const n = new Map(counts.map((c) => [c.sourceId, c._count]));
    return {
      items: items.map((s) => ({
        key: s.key,
        act: s.act,
        title: s.title,
        sourceUrl: s.sourceUrl,
        fileSha256: s.fileSha256,
        versionNote: s.versionNote,
        retrievedAt: s.retrievedAt.toISOString(),
        ingestedAt: s.ingestedAt.toISOString(),
        sectionCount: n.get(s.id) ?? 0,
      })),
      mappingCount,
    };
  }

  async search(q: z.infer<typeof LegalSearchQuery>) {
    const items = await this.retrieve(q.q, q.act ? [q.act] : null, q.limit);
    return { items, corpusEmpty: await this.empty() };
  }

  async section(act: string, section: string) {
    const parts = await this.db.legalSection.findMany({
      where: { act, section, current: true },
      orderBy: { ordinal: 'asc' },
    });
    const first = parts[0];
    if (!first) throw problems.notFound(`${act} section ${section}`);
    const [source, from, to] = await Promise.all([
      this.db.legalSource.findUniqueOrThrow({ where: { id: first.sourceId } }),
      this.db.sectionMapping.findMany({ where: { toAct: act, toSection: section, current: true } }),
      this.db.sectionMapping.findMany({
        where: { fromAct: act, fromSection: section, current: true },
      }),
    ]);
    return {
      act,
      section,
      citation: citationOf(act, section),
      title: first.title,
      chapter: first.chapter,
      parts: parts.map((p) => ({ subsection: p.subsection, text: p.text })),
      source: provenance(source),
      mapsFrom: from.map((m) => ({ act: m.fromAct, section: m.fromSection, note: m.note })),
      mapsTo: to.map((m) => ({ act: m.toAct, section: m.toSection, note: m.note })),
    };
  }

  async map(old: string) {
    const [act = '', section = ''] = old.toUpperCase().split('-');
    const rows = await this.db.sectionMapping.findMany({
      where: { fromAct: act, fromSection: section, current: true },
    });
    const titles = rows.length
      ? await this.db.legalSection.findMany({
          where: {
            current: true,
            OR: rows.map((r) => ({ act: r.toAct, section: r.toSection })),
          },
          orderBy: { ordinal: 'asc' },
        })
      : [];
    const titleOf = new Map(titles.map((t) => [`${t.act}:${t.section}`, t.title]));
    const src = rows[0]
      ? await this.db.legalSource.findUnique({ where: { id: rows[0].sourceId } })
      : null;
    return {
      from: { act, section },
      targets: rows.map((r) => ({
        act: r.toAct,
        section: r.toSection,
        citation: citationOf(r.toAct, r.toSection),
        note: r.note,
        title: titleOf.get(`${r.toAct}:${r.toSection}`) ?? null,
      })),
      source: src ? provenance(src) : null,
    };
  }

  async suggest(actor: Actor, caseId: string, b: z.infer<typeof LegalSuggestRequest>, meta: Meta) {
    const { case: c } = await this.access.authorize(actor, 'case.view', caseId, meta);
    const text = b.text ?? [c.title, c.description ?? ''].join('. ');
    const raw = await this.retrieve(text, b.acts ?? ['BNS', 'BNSS', 'BSA'], 10, false);
    // Post-check (spec §14.3): never return a section that is not in the stored corpus.
    const exist = raw.length
      ? await this.db.legalSection.findMany({
          where: {
            current: true,
            OR: raw.map((h) => ({ act: h.act, section: h.section })),
          },
          select: { act: true, section: true },
        })
      : [];
    const ok = new Set(exist.map((e) => `${e.act}:${e.section}`));
    const items = raw.filter((h) => ok.has(`${h.act}:${h.section}`));
    await this.audit.record({
      ...actorFields(actor),
      action: 'legal.suggest',
      resourceType: 'Case',
      resourceId: caseId,
      caseId,
      result: 'ALLOW',
      reason: `${items.length} candidates`,
      ...meta,
    });
    return {
      items,
      lowConfidence: items.length === 0 || (items[0]?.matchedTerms.length ?? 0) < 2,
      notice: SUGGESTION_NOTICE,
      corpusEmpty: await this.empty(),
      droppedUncited: raw.length - items.length,
    };
  }

  // ---- retrieval ------------------------------------------------------------------------------------------------

  private retrieve(text: string, acts: string[] | null, limit: number, citations = true) {
    return retrieveSections(this.db, text, acts, limit, citations);
  }

  private async empty() {
    return (await this.db.legalSection.count({ where: { current: true } })) === 0;
  }
}

/** Hybrid retrieval, shared by the API and the E8 evaluation. */
export async function retrieveSections(
  db: PrismaClient,
  text: string,
  acts: string[] | null,
  limit: number,
  citations = true,
) {
  const actFilter = acts?.length ? Prisma.sql`AND s.act IN (${Prisma.join(acts)})` : Prisma.empty;
  const rows = await db.$queryRaw<Row[]>`
      WITH q AS (SELECT replace(plainto_tsquery('english', ${text})::text, '&', '|') AS qs),
      tq AS (SELECT CASE WHEN qs = '' THEN NULL ELSE to_tsquery('english', qs) END AS t FROM q),
      fts AS (
        SELECT s.id, row_number() OVER (ORDER BY ts_rank_cd(s.tsv, tq.t, 32) DESC) AS r
        FROM "LegalSection" s, tq
        WHERE s.current AND tq.t IS NOT NULL AND s.tsv @@ tq.t ${actFilter}
        ORDER BY ts_rank_cd(s.tsv, tq.t, 32) DESC LIMIT 50
      ),
      trg AS (
        SELECT s.id, row_number() OVER (ORDER BY word_similarity(s.title, ${text}) DESC) AS r
        FROM "LegalSection" s
        WHERE s.current AND s.title <% ${text} ${actFilter}
        ORDER BY word_similarity(s.title, ${text}) DESC LIMIT 50
      ),
      fused AS (
        SELECT id, sum(1.0 / (${RRF_K} + r))::float8 AS score
        FROM (SELECT * FROM fts UNION ALL SELECT * FROM trg) u GROUP BY id
      )
      SELECT s.id, s.act, s.section, s.subsection, s.title, s.chapter, s."sourceId", f.score,
        ts_headline('english', s.text, coalesce(tq.t, plainto_tsquery('english', ${text})), ${HEADLINE}) AS excerpt
      FROM fused f JOIN "LegalSection" s ON s.id = f.id, tq
      ORDER BY f.score DESC, s.ordinal ASC
      LIMIT ${limit}`;

  const cited = citations ? parseCitation(text) : null;
  const direct = cited
    ? await db.legalSection.findMany({
        where: {
          current: true,
          section: cited.section,
          ...(cited.subsection ? { subsection: cited.subsection } : {}),
          ...(cited.act ? { act: cited.act } : acts?.length ? { act: { in: acts } } : {}),
        },
        orderBy: { ordinal: 'asc' },
        take: 5,
      })
    : [];
  const all: Row[] = [
    ...direct.map((d) => ({
      id: d.id,
      act: d.act,
      section: d.section,
      subsection: d.subsection,
      title: d.title,
      chapter: d.chapter,
      sourceId: d.sourceId,
      score: 1,
      excerpt: d.text.slice(0, 280) + (d.text.length > 280 ? ' …' : ''),
    })),
    ...rows.filter((r) => !direct.some((d) => d.id === r.id)),
  ].slice(0, limit);

  const sources = await db.legalSource.findMany({
    where: { id: { in: [...new Set(all.map((r) => r.sourceId))] } },
  });
  const src = new Map(sources.map((s) => [s.id, provenance(s)]));
  return all.flatMap((r) => {
    const source = src.get(r.sourceId);
    if (!source) return [];
    return [
      {
        act: r.act,
        section: r.section,
        subsection: r.subsection,
        citation: citationOf(r.act, r.section, r.subsection),
        title: r.title,
        chapter: r.chapter,
        excerpt: r.excerpt,
        matchedTerms: terms(r.excerpt),
        score: Number(r.score),
        source,
      },
    ];
  });
}

const provenance = (s: LegalSource) => ({
  sourceKey: s.key,
  versionNote: s.versionNote,
  fileSha256: s.fileSha256,
  sourceUrl: s.sourceUrl,
});
