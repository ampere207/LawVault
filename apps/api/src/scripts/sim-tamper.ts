// `make sim-tamper EV=LV-EV-YYYY-NNNNNN` (dev only, spec §24 P1.4): simulates an insider substituting the stored
// ciphertext of one evidence item on BOTH backends — a flipped byte re-added to IPFS (the DB locator is repointed, as
// a compromised admin would) and a new tampered S3 object version. The ledger and custody history are untouched; the
// next integrity check must report MISMATCH and block content.
import { PrismaPg } from '@prisma/adapter-pg';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { config } from '../common/config';
import { PrismaClient } from '../generated/prisma/client';
import { IpfsClusterStore } from '../modules/storage/ipfs-store';
import { S3Store } from '../modules/storage/s3-store';

async function readAll(it: AsyncIterable<Uint8Array>) {
  const parts: Buffer[] = [];
  for await (const p of it) parts.push(Buffer.from(p));
  return Buffer.concat(parts);
}

async function main() {
  const c = config();
  if (c.NODE_ENV === 'production')
    throw new Error('refusing to tamper with evidence in production');
  if (!c.S3_KEY || !c.S3_SECRET) throw new Error('S3_KEY/S3_SECRET must be set');
  const code = process.argv[2];
  const db = new PrismaClient({ adapter: new PrismaPg({ connectionString: c.DATABASE_URL }) });
  const dir = mkdtempSync(join(tmpdir(), 'lv-tamper-'));
  try {
    const ev = await db.evidence.findFirst({
      where: code ? { code } : {},
      orderBy: { createdAt: 'desc' },
      include: { storage: true },
    });
    if (!ev) throw new Error(code ? `no evidence ${code}` : 'no evidence yet');
    const ipfs = new IpfsClusterStore(
      c.IPFS_CLUSTER_URL,
      c.IPFS_API_URLS.split(',').map((u) => u.trim()),
      c.IPFS_REPLICATION,
    );
    const s3 = new S3Store({
      endpoint: c.S3_ENDPOINT,
      region: c.S3_REGION,
      bucket: c.S3_BUCKET,
      accessKeyId: c.S3_KEY,
      secretAccessKey: c.S3_SECRET,
      lockDays: c.S3_LOCK_DAYS,
    });
    for (const so of ev.storage) {
      const store = so.backend === 'IPFS' ? ipfs : s3;
      const bytes = await readAll(await store.get(so.locator));
      const at = Math.floor(bytes.length / 2);
      bytes[at] = (bytes[at] ?? 0) ^ 0xff;
      const file = join(dir, so.id);
      writeFileSync(file, bytes);
      const locator = await store.put(file, bytes.length, so.locator);
      if (locator !== so.locator)
        await db.storageObject.update({ where: { id: so.id }, data: { locator } });
      console.log(`tampered ${so.backend} copy of ${ev.code} (1 byte flipped at offset ${at})`);
    }
    console.log(`Run "Run integrity check" on ${ev.code}: expect MISMATCH and blocked content.`);
  } finally {
    rmSync(dir, { recursive: true, force: true });
    await db.$disconnect();
  }
}

main().catch((e: unknown) => {
  console.error((e as Error).message);
  process.exit(1);
});
