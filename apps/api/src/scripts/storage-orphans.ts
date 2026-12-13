// Orphaned-storage report (open work plan step 8): IPFS pins and S3 object versions that no evidence row, derivative
// or dossier references, older than N days (default 7). REPORT ONLY: this script makes list, head and retention
// reads and has no delete call. Removing anything is a separate run that needs its own approval, and it must
// skip every object under object lock or legal hold (never bypassing governance retention).
//
//   make storage-orphans [ORPHAN_MIN_AGE_DAYS=7]
//
// Writes infra/.data/reports/storage-orphans-<time>.json (gitignored: it lists locators) and prints a summary.
import {
  GetObjectLegalHoldCommand,
  GetObjectRetentionCommand,
  ListObjectVersionsCommand,
  S3Client,
} from '@aws-sdk/client-s3';
import { PrismaPg } from '@prisma/adapter-pg';
import { mkdirSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { config } from '../common/config';
import { PrismaClient } from '../generated/prisma/client';
import { classify, referencedLocators, type StoredItem } from '../modules/storage/orphans';

const ROOT = resolve(__dirname, '../../../..');

async function ipfsPins(clusterUrl: string): Promise<StoredItem[]> {
  const r = await fetch(`${clusterUrl}/allocations?filter=all`);
  if (!r.ok) throw new Error(`cluster allocations returned ${r.status}`);
  const text = (await r.text()).trim();
  const rows = (
    text.startsWith('[')
      ? (JSON.parse(text) as unknown[])
      : text
          .split('\n')
          .filter(Boolean)
          .map((l) => JSON.parse(l) as unknown)
  ) as Array<{ cid?: string | { '/': string }; timestamp?: string }>;
  return rows.flatMap((p) => {
    const cid = typeof p.cid === 'string' ? p.cid : p.cid?.['/'];
    if (!cid) return [];
    return [{ backend: 'IPFS' as const, locator: cid, at: new Date(p.timestamp ?? 0) }];
  });
}

async function s3Versions(s3: S3Client, bucket: string): Promise<StoredItem[]> {
  const out: StoredItem[] = [];
  let KeyMarker: string | undefined;
  let VersionIdMarker: string | undefined;
  do {
    const page = await s3.send(
      new ListObjectVersionsCommand({ Bucket: bucket, KeyMarker, VersionIdMarker }),
    );
    for (const v of page.Versions ?? []) {
      if (!v.Key || !v.VersionId) continue;
      out.push({
        backend: 'S3',
        locator: v.Key,
        versionId: v.VersionId,
        at: v.LastModified ?? new Date(0),
        ...(v.Size !== undefined ? { size: v.Size } : {}),
      });
    }
    KeyMarker = page.IsTruncated ? page.NextKeyMarker : undefined;
    VersionIdMarker = page.IsTruncated ? page.NextVersionIdMarker : undefined;
  } while (KeyMarker);
  return out;
}

/** Retention and legal hold, read only for the versions that would otherwise be orphans. */
async function lockState(s3: S3Client, bucket: string, it: StoredItem) {
  const q = { Bucket: bucket, Key: it.locator, VersionId: it.versionId };
  const retention = await s3.send(new GetObjectRetentionCommand(q)).catch(() => null);
  const hold = await s3.send(new GetObjectLegalHoldCommand(q)).catch(() => null);
  return {
    retainUntil: retention?.Retention?.RetainUntilDate ?? null,
    legalHold: hold?.LegalHold?.Status === 'ON',
  };
}

async function main() {
  const c = config();
  if (!c.S3_KEY || !c.S3_SECRET) throw new Error('S3_KEY/S3_SECRET must be set');
  const minAgeDays = Number(process.env['ORPHAN_MIN_AGE_DAYS'] ?? 7);
  if (!Number.isFinite(minAgeDays) || minAgeDays < 1)
    throw new Error('ORPHAN_MIN_AGE_DAYS must be at least 1');
  const now = new Date();
  const db = new PrismaClient({ adapter: new PrismaPg({ connectionString: c.DATABASE_URL }) });
  const s3 = new S3Client({
    endpoint: c.S3_ENDPOINT,
    region: c.S3_REGION,
    forcePathStyle: true,
    credentials: { accessKeyId: c.S3_KEY, secretAccessKey: c.S3_SECRET },
  });
  try {
    // References are read before the stores are listed: an object stored after this point is younger than
    // the minimum age, so a race with an upload in progress can only make it TOO_NEW, never ORPHAN.
    const [objects, dossiers, evidence] = await Promise.all([
      db.storageObject.findMany({ select: { backend: true, locator: true } }),
      db.dossier.findMany({ select: { storage: true } }),
      db.evidence.findMany({ select: { sha256: true } }),
    ]);
    const refs = referencedLocators(
      objects,
      dossiers.map((d) => d.storage),
    );
    const registered = new Set(evidence.map((e) => e.sha256));
    const items = [...(await ipfsPins(c.IPFS_CLUSTER_URL)), ...(await s3Versions(s3, c.S3_BUCKET))];
    const first = classify(items, refs, registered, now, minAgeDays);
    for (const it of first)
      if (it.status === 'ORPHAN' && it.backend === 'S3')
        Object.assign(it, await lockState(s3, c.S3_BUCKET, it));
    const result = classify(first, refs, registered, now, minAgeDays);

    const tally = (backend: string) => {
      const mine = result.filter((r) => r.backend === backend);
      const orphans = mine.filter((r) => r.status === 'ORPHAN');
      return {
        listed: mine.length,
        referenced: mine.filter((r) => r.status === 'REFERENCED').length,
        tooNew: mine.filter((r) => r.status === 'TOO_NEW').length,
        orphans: orphans.length,
        orphanBytes: orphans.reduce((n, r) => n + (r.size ?? 0), 0),
        deletableNow: orphans.filter((r) => r.deletableNow).length,
        held: orphans.filter((r) => r.heldBy).length,
        sameFileRegistered: orphans.filter((r) => r.sameFileRegistered).length,
      };
    };
    const report = {
      mode: 'DRY_RUN',
      generatedAt: now.toISOString(),
      minAgeDays,
      references: { storageObjects: objects.length, dossiers: dossiers.length },
      ipfs: tally('IPFS'),
      s3: tally('S3'),
      orphans: result
        .filter((r) => r.status === 'ORPHAN')
        .map((r) => ({
          backend: r.backend,
          locator: r.locator,
          versionId: r.versionId ?? null,
          storedAt: r.at.toISOString(),
          ageDays: r.ageDays,
          size: r.size ?? null,
          heldBy: r.heldBy,
          deletableNow: r.deletableNow,
          sameFileRegistered: r.sameFileRegistered,
        })),
      note:
        'Report only; nothing was deleted. A deletion run needs separate approval, re-checks every ' +
        'reference at run time, and skips anything under object lock or legal hold.',
    };
    const dir = join(ROOT, 'infra', '.data', 'reports');
    mkdirSync(dir, { recursive: true });
    const file = join(dir, `storage-orphans-${now.toISOString().replace(/[:.]/g, '-')}.json`);
    writeFileSync(file, JSON.stringify(report, null, 2) + '\n', { mode: 0o600 });
    console.log(`Orphaned storage (DRY RUN, older than ${minAgeDays} days): nothing was deleted`);
    for (const k of ['ipfs', 's3'] as const) {
      const t = report[k];
      console.log(
        `  ${k.toUpperCase().padEnd(4)} listed ${t.listed}, referenced ${t.referenced}, too new ${t.tooNew}, ` +
          `orphans ${t.orphans} (${k === 'ipfs' ? 'sizes not listed by the cluster' : `${t.orphanBytes} bytes`}; ` +
          `${t.held} held by lock/legal hold, ` +
          `${t.deletableNow} deletable now; ${t.sameFileRegistered} are files registered under another copy)`,
      );
    }
    console.log(`  report: ${file.replace(`${ROOT}/`, '')}`);
  } finally {
    await db.$disconnect();
  }
}

main().catch((e: unknown) => {
  console.error(`storage-orphans failed: ${(e as Error).message}`);
  process.exit(1);
});
