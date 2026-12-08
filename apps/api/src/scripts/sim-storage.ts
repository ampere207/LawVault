// Storage fault injection for the resilience demo and E10 (dev only, spec §17). Runs inside the api container
// (it needs the internal network):
//   node dist/scripts/sim-storage.js missing <EV-code>   delete the S3 replica object (a delete marker; the locked
//                                                         version stays, as object lock requires)
//   node dist/scripts/sim-storage.js corrupt <EV-code>   write a one-byte-different new version of the S3 replica
// The ledger, the database and the IPFS primary are untouched: the monitor must find the fault on its own.
// IPFS outages are simulated by stopping the Kubo containers (`make sim-outage`).
import { DeleteObjectCommand, S3Client } from '@aws-sdk/client-s3';
import { PrismaPg } from '@prisma/adapter-pg';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { config } from '../common/config';
import { PrismaClient } from '../generated/prisma/client';
import { S3Store } from '../modules/storage/s3-store';

async function readAll(it: AsyncIterable<Uint8Array>) {
  const parts: Buffer[] = [];
  for await (const p of it) parts.push(Buffer.from(p));
  return Buffer.concat(parts);
}

async function main() {
  const c = config();
  if (c.NODE_ENV === 'production') throw new Error('refusing to inject faults in production');
  if (!c.S3_KEY || !c.S3_SECRET) throw new Error('S3_KEY/S3_SECRET must be set');
  const [mode, code] = process.argv.slice(2);
  if ((mode !== 'missing' && mode !== 'corrupt') || !code)
    throw new Error('usage: sim-storage.js missing|corrupt LV-EV-YYYY-NNNNNN');
  const db = new PrismaClient({ adapter: new PrismaPg({ connectionString: c.DATABASE_URL }) });
  try {
    const ev = await db.evidence.findUnique({ where: { code }, include: { storage: true } });
    const so = ev?.storage.find((s) => s.backend === 'S3' && !s.quarantinedAt);
    if (!ev || !so) throw new Error(`no live S3 copy for ${code}`);
    if (mode === 'missing') {
      const s3 = new S3Client({
        endpoint: c.S3_ENDPOINT,
        region: c.S3_REGION,
        forcePathStyle: true,
        credentials: { accessKeyId: c.S3_KEY, secretAccessKey: c.S3_SECRET },
      });
      await s3.send(new DeleteObjectCommand({ Bucket: c.S3_BUCKET, Key: so.locator }));
      console.log(`${new Date().toISOString()} deleted S3 replica of ${code} (delete marker)`);
      return;
    }
    const store = new S3Store({
      endpoint: c.S3_ENDPOINT,
      region: c.S3_REGION,
      bucket: c.S3_BUCKET,
      accessKeyId: c.S3_KEY,
      secretAccessKey: c.S3_SECRET,
      lockDays: c.S3_LOCK_DAYS,
    });
    const bytes = await readAll(await store.get(so.locator));
    const at = Math.floor(bytes.length / 2);
    bytes[at] = (bytes[at] ?? 0) ^ 0xff;
    const dir = mkdtempSync(join(tmpdir(), 'lv-sim-'));
    try {
      const file = join(dir, 'x');
      writeFileSync(file, bytes);
      await store.put(file, bytes.length, so.locator);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
    console.log(`${new Date().toISOString()} corrupted S3 replica of ${code} (byte ${at} flipped)`);
  } finally {
    await db.$disconnect();
  }
}

main().catch((e: unknown) => {
  console.error((e as Error).message);
  process.exit(1);
});
