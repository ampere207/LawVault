// `make legal-ingest`: load the official texts registered in docs/legal/sources.yaml (spec §14.1). Refuses to run
// if any file's SHA-256 differs from the registry. Prints counts and parser warnings for a person to check.
import { execFileSync } from 'node:child_process';
import { resolve } from 'node:path';
import { PrismaPg } from '@prisma/adapter-pg';
import { config } from '../common/config';
import { PrismaClient } from '../generated/prisma/client';
import { ingestRegistry, readRegistry } from '../modules/legal/ingest';

const ROOT = resolve(process.env['LAWVAULT_ROOT'] ?? '.');

/** PDF → text through the AI service's pypdf helper (layout mode keeps section lines intact). */
const extract = (path: string) =>
  execFileSync(
    'uv',
    ['run', '--project', 'services/ai', 'python', '-m', 'lawvault_ai.legal.pdftext', path],
    { cwd: ROOT, maxBuffer: 256 * 1024 * 1024, encoding: 'utf8' },
  );

async function main() {
  const registry = resolve(
    ROOT,
    process.argv.slice(2).find((a) => !a.startsWith('--')) ?? 'docs/legal/sources.yaml',
  );
  const entries = readRegistry(registry);
  if (entries.length === 0) {
    console.log(`legal-ingest: ${registry} lists no sources yet — nothing to do.`);
    return;
  }
  const db = new PrismaClient({
    adapter: new PrismaPg({ connectionString: config().DATABASE_URL }),
  });
  try {
    const reports = await ingestRegistry(db, entries, ROOT, extract, {
      reparse: process.argv.includes('--reparse'),
    });
    for (const r of reports) {
      console.log(`${r.key.padEnd(24)} ${r.status.padEnd(10)} ${r.count} rows`);
      for (const w of r.warnings) console.log(`  ! ${w}`);
    }
  } finally {
    await db.$disconnect();
  }
}

void main().catch((e: unknown) => {
  console.error(e instanceof Error ? e.message : e);
  process.exitCode = 1;
});
