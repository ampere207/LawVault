// `make seed` (dev only): orgs + personas with pre-enrolled TOTP. Prints secrets ONCE to the terminal for dev
// sign-in (spec §23.4). Extended with the demo case and evidence in P1.8.
import { PrismaPg } from '@prisma/adapter-pg';
import { config } from '../common/config';
import { PrismaClient } from '../generated/prisma/client';
import { seedCore } from './seed-core';

async function main() {
  const c = config();
  if (c.NODE_ENV === 'production') throw new Error('refusing to seed demo users in production');
  if (!c.MFA_SECRET_KEY)
    throw new Error('MFA_SECRET_KEY must be set so seeded TOTP secrets survive API restarts');
  const password = process.env['SEED_PASSWORD'];
  if (!password || password.length < 12) throw new Error('SEED_PASSWORD (>= 12 chars) must be set');
  const db = new PrismaClient({ adapter: new PrismaPg({ connectionString: c.DATABASE_URL }) });
  try {
    const { created } = await seedCore(db, {
      password,
      mfaKey: Buffer.from(c.MFA_SECRET_KEY, 'base64'),
      enrollMfa: true,
    });
    if (created.length === 0) {
      console.log(
        'seed: personas already exist — nothing changed (TOTP secrets were shown when they were created).',
      );
      return;
    }
    console.log('\nDEV ONLY — add these to an authenticator app (shown once):\n');
    for (const u of created) console.log(`  ${u.username.padEnd(20)} TOTP secret: ${u.totpSecret}`);
    console.log('\nPassword for all personas: the SEED_PASSWORD from infra/.env\n');
  } finally {
    await db.$disconnect();
  }
}
void main().catch((e: unknown) => {
  console.error(e instanceof Error ? e.message : e);
  process.exitCode = 1;
});
