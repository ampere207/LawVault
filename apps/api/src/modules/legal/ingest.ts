import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { isAbsolute, join } from 'node:path';
import { parse as parseYaml } from 'yaml';
import { z } from 'zod';
import type { PrismaClient } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { normalizeGazette } from './gazette';
import { parseNcrbSectionTable } from './ncrb-table';
import { parseAct, parseMappingCsv } from './parse';

/** One entry of docs/legal/sources.yaml (spec §14.1). */
const Entry = z.object({
  key: z.string().regex(/^[a-z0-9-]+$/),
  kind: z.enum(['act', 'mapping']),
  act: z
    .string()
    .regex(/^[A-Z]{2,8}$/)
    .optional(),
  title: z.string().min(3),
  url: z.url(),
  retrievedAt: z.coerce.date(),
  file: z.string().min(1),
  sha256: z.string().regex(/^[0-9a-f]{64}$/, 'lowercase hex SHA-256 of the file as downloaded'),
  versionNote: z.string().min(3),
  /** indiacode: "N. Title.—text" lines. gazette: Gazette of India print with marginal-note titles. */
  layout: z.enum(['indiacode', 'gazette']).optional(), // default indiacode
  format: z.enum(['csv', 'ncrb-html']).optional(), // mappings; default csv
});
const Registry = z.object({ sources: z.array(Entry).default([]) });
export type RegistryEntry = z.infer<typeof Entry>;

export interface IngestReport {
  key: string;
  status: 'ingested' | 'reparsed' | 'unchanged';
  count: number;
  warnings: string[];
}

export class IngestRefused extends Error {}

/** Turns a registered PDF into plain text (the Python helper in services/ai); .txt files are read as they are. */
export type TextExtractor = (path: string) => string;

export function readRegistry(path: string): RegistryEntry[] {
  return Registry.parse(parseYaml(readFileSync(path, 'utf8')) ?? {}).sources;
}

/**
 * Loads every registered source whose file hash matches the registry. A mismatch refuses the whole run before
 * anything is written. Re-running with the same files changes nothing; a new file for an Act becomes current and
 * the older version is kept (not current) for traceability.
 */
export async function ingestRegistry(
  db: PrismaClient,
  entries: RegistryEntry[],
  root: string,
  extract: TextExtractor,
  /** Re-parse files already loaded (same hash, still current) after a parser change. Rows are derived data:
   * they are rebuilt from the same pinned file under the same source record. */
  opts: { reparse?: boolean } = {},
): Promise<IngestReport[]> {
  const loaded = entries.map((e) => {
    if (e.kind === 'act' && !e.act) throw new IngestRefused(`${e.key}: an act entry needs "act"`);
    const path = isAbsolute(e.file) ? e.file : join(root, e.file);
    const bytes = readFileSync(path);
    const sha = createHash('sha256').update(bytes).digest('hex');
    if (sha !== e.sha256)
      throw new IngestRefused(
        `${e.key}: file SHA-256 ${sha} does not match the registry (${e.sha256}); nothing was ingested.`,
      );
    return { e, path, bytes };
  });

  const reports: IngestReport[] = [];
  for (const { e, path, bytes } of loaded) {
    const known = await db.legalSource.findUnique({
      where: { key_fileSha256: { key: e.key, fileSha256: e.sha256 } },
    });
    if (known && !(opts.reparse && known.current)) {
      reports.push({ key: e.key, status: 'unchanged', count: 0, warnings: [] });
      continue;
    }
    const text = path.toLowerCase().endsWith('.pdf') ? extract(path) : bytes.toString('utf8');
    const sourceId = known?.id ?? uuidv7();
    const status = known ? 'reparsed' : 'ingested';
    const source = {
      id: sourceId,
      key: e.key,
      act: e.kind === 'act' ? (e.act ?? '') : 'MAPPING',
      title: e.title,
      sourceUrl: e.url,
      fileSha256: e.sha256,
      versionNote: e.versionNote,
      retrievedAt: e.retrievedAt,
    };
    if (e.kind === 'act') {
      const act = e.act ?? '';
      const g = e.layout === 'gazette' ? normalizeGazette(text) : null;
      const parsed = parseAct(g ? g.text : text);
      if (g) parsed.warnings.unshift(...g.warnings);
      if (parsed.sections.length === 0)
        throw new IngestRefused(`${e.key}: no sections found (${parsed.warnings.join(' ')})`);
      await db.$transaction(async (tx) => {
        if (known) {
          await tx.legalSection.deleteMany({ where: { sourceId } });
        } else {
          await tx.legalSource.updateMany({
            where: { act, current: true },
            data: { current: false },
          });
          await tx.legalSection.updateMany({
            where: { act, current: true },
            data: { current: false },
          });
          await tx.legalSource.create({ data: source });
        }
        await tx.legalSection.createMany({
          data: parsed.sections.map((s) => ({ id: uuidv7(), sourceId, act, ...s })),
        });
      });
      reports.push({
        key: e.key,
        status,
        count: parsed.sections.length,
        warnings: parsed.warnings,
      });
    } else {
      const parsed = e.format === 'ncrb-html' ? parseNcrbSectionTable(text) : parseMappingCsv(text);
      if (parsed.rows.length === 0)
        throw new IngestRefused(`${e.key}: no mapping rows (${parsed.warnings.join(' ')})`);
      await db.$transaction(async (tx) => {
        if (known) {
          await tx.sectionMapping.deleteMany({ where: { sourceId } });
        } else {
          const old = await tx.legalSource.findMany({ where: { key: e.key, current: true } });
          const oldIds = old.map((o) => o.id);
          await tx.legalSource.updateMany({
            where: { id: { in: oldIds } },
            data: { current: false },
          });
          await tx.sectionMapping.updateMany({
            where: { sourceId: { in: oldIds } },
            data: { current: false },
          });
          await tx.legalSource.create({ data: source });
        }
        await tx.sectionMapping.createMany({
          data: parsed.rows.map((r) => ({ id: uuidv7(), sourceId, ...r })),
        });
      });
      reports.push({
        key: e.key,
        status,
        count: parsed.rows.length,
        warnings: parsed.warnings,
      });
    }
  }
  return reports;
}
