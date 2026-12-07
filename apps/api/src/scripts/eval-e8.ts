// `make eval-e8`: E8 legal retrieval (spec §22) against the ingested corpus. Questions and gold sections come from
// eval/datasets/e8/questions.yaml, prepared with faculty / legal input (never invented). Reports Recall@5,
// Recall@10, MRR and citation validity (every returned citation must exist in the stored corpus: target 100 %).
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { PrismaPg } from '@prisma/adapter-pg';
import { parse as parseYaml } from 'yaml';
import { z } from 'zod';
import { config } from '../common/config';
import { PrismaClient } from '../generated/prisma/client';
import { retrieveSections } from '../modules/legal/legal.service';

const ROOT = resolve(process.env['LAWVAULT_ROOT'] ?? '.');
const Dataset = z.object({
  questions: z
    .array(
      z.object({
        id: z.string(),
        question: z.string().min(5),
        gold: z.array(z.string().regex(/^[A-Z]{2,8} §\d{1,3}[A-Z]{0,3}$/)).min(1),
        acts: z.array(z.string()).optional(),
      }),
    )
    .default([]),
});

async function main() {
  const data = Dataset.parse(
    parseYaml(readFileSync(resolve(ROOT, 'eval/datasets/e8/questions.yaml'), 'utf8')) ?? {},
  );
  const db = new PrismaClient({
    adapter: new PrismaPg({ connectionString: config().DATABASE_URL }),
  });
  try {
    const sources = await db.legalSource.findMany({ where: { current: true } });
    const stored = new Set(
      (
        await db.legalSection.findMany({
          where: { current: true },
          select: { act: true, section: true },
        })
      ).map((s) => `${s.act} §${s.section}`),
    );
    let r5 = 0;
    let r10 = 0;
    let rr = 0;
    let cited = 0;
    let valid = 0;
    const perQuestion = [];
    for (const q of data.questions) {
      const hits = await retrieveSections(db, q.question, q.acts ?? null, 10);
      const ranked = [...new Set(hits.map((h) => `${h.act} §${h.section}`))];
      cited += ranked.length;
      valid += ranked.filter((c) => stored.has(c)).length;
      const rank = ranked.findIndex((c) => q.gold.includes(c));
      if (rank >= 0 && rank < 5) r5++;
      if (rank >= 0 && rank < 10) r10++;
      if (rank >= 0) rr += 1 / (rank + 1);
      perQuestion.push({
        id: q.id,
        gold: q.gold,
        top: ranked.slice(0, 5),
        firstGoldRank: rank + 1 || null,
      });
    }
    const n = data.questions.length;
    const result = {
      experiment: 'E8',
      runAt: new Date().toISOString(),
      retrieval:
        'citation lookup + Postgres full text + title trigram, reciprocal rank fusion (k=60)',
      corpus: sources.map((s) => ({
        key: s.key,
        act: s.act,
        sha256: s.fileSha256,
        version: s.versionNote,
      })),
      questions: n,
      recallAt5: n ? r5 / n : null,
      recallAt10: n ? r10 / n : null,
      mrr: n ? rr / n : null,
      citationValidity: cited ? valid / cited : null,
      perQuestion,
    };
    const out = resolve(ROOT, 'eval/results/e8_legal.json');
    mkdirSync(dirname(out), { recursive: true });
    writeFileSync(out, `${JSON.stringify(result, null, 2)}\n`);
    const pct = (x: number | null) => (x === null ? 'n/a' : `${(x * 100).toFixed(1)} %`);
    console.log(
      `E8: ${n} questions · Recall@5 ${pct(result.recallAt5)} · Recall@10 ${pct(result.recallAt10)} · ` +
        `MRR ${result.mrr?.toFixed(3) ?? 'n/a'} · citation validity ${pct(result.citationValidity)}`,
    );
    if (n === 0)
      console.log(
        'No questions yet: add gold questions prepared with legal input to eval/datasets/e8/.',
      );
    if (result.citationValidity !== null && result.citationValidity < 1) process.exitCode = 1;
  } finally {
    await db.$disconnect();
  }
}

void main().catch((e: unknown) => {
  console.error(e instanceof Error ? e.message : e);
  process.exitCode = 1;
});
