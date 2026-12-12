// Spins up real Postgres (the project's PostGIS + pgvector image) and Redis with testcontainers, applies the
// committed migrations, and seeds orgs + personas. Shared by the API e2e suites.
import { PostgreSqlContainer, type StartedPostgreSqlContainer } from '@testcontainers/postgresql';
import { RedisContainer, type StartedRedisContainer } from '@testcontainers/redis';
import type { NestFastifyApplication } from '@nestjs/platform-fastify';
import { PrismaPg } from '@prisma/adapter-pg';
import { randomBytes } from 'node:crypto';
import { mkdtempSync, readdirSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { Client } from 'pg';
import { generate } from 'otplib';
import { createApp } from '../../src/bootstrap';
import { resetConfig } from '../../src/common/config';
import { PrismaClient } from '../../src/generated/prisma/client';
import { seedCore } from '../../src/scripts/seed-core';

export const PASSWORD = 'Correct-Horse-Battery-9';

export interface TestEnv {
  app: NestFastifyApplication;
  db: PrismaClient;
  secrets: Record<string, string>;
  stop: () => Promise<void>;
}

async function migrate(url: string) {
  const dir = join(__dirname, '../../prisma/migrations');
  const client = new Client({ connectionString: url });
  await client.connect();
  for (const m of readdirSync(dir)
    .filter((d) => /^\d+_/.test(d))
    .sort())
    await client.query(readFileSync(join(dir, m, 'migration.sql'), 'utf8'));
  await client.end();
}

export async function startEnv(): Promise<TestEnv> {
  const [pg, redis]: [StartedPostgreSqlContainer, StartedRedisContainer] = await Promise.all([
    new PostgreSqlContainer('lawvault/postgres:16-postgis-pgvector').start(),
    new RedisContainer('redis:7.4-alpine').start(),
  ]);
  const mfaKey = randomBytes(32);
  const uploadDir = mkdtempSync(join(tmpdir(), 'lv-uploads-'));
  Object.assign(process.env, {
    NODE_ENV: 'test',
    DATABASE_URL: pg.getConnectionUri(),
    REDIS_URL: redis.getConnectionUrl(),
    MFA_SECRET_KEY: mfaKey.toString('base64'),
    COOKIE_SECURE: 'false',
    LOG_LEVEL: 'silent',
    // Evidence storage uses the in-process fakes (Vault/IPFS/S3 adapters are smoke-tested against `make up`).
    STORAGE_MODE: 'memory',
    // Ledger: in-process mock with the chaincode's rules (Fabric itself is exercised by `make fabric-up` + smoke).
    LEDGER_MODE: 'mock',
    UPLOAD_DIR: uploadDir,
    // Audit batches only on demand, so other suites' counts stay deterministic (audit-batch.e2e drives them).
    AUDIT_BATCH_INTERVAL: '0',
    // No calls to Google from tests; the status list is exercised with a fake in attestation.test.ts.
    ATTESTATION_STATUS_URL: '',
  });
  delete process.env['JWT_PRIVATE_KEY_PATH'];
  resetConfig();
  await migrate(pg.getConnectionUri());

  const db = new PrismaClient({
    adapter: new PrismaPg({ connectionString: pg.getConnectionUri() }),
  });
  const { created } = await seedCore(db, { password: PASSWORD, mfaKey, enrollMfa: true });
  const secrets = Object.fromEntries(created.map((c) => [c.username, c.totpSecret ?? '']));

  const app = await createApp({ logger: false });
  await app.init();
  await app.getHttpAdapter().getInstance().ready();

  return {
    app,
    db,
    secrets,
    stop: async () => {
      await app.close();
      await db.$disconnect();
      await Promise.all([pg.stop(), redis.stop()]);
      rmSync(uploadDir, { recursive: true, force: true });
    },
  };
}

/** Test-only narrowing: fails loudly instead of using a non-null assertion. */
export function required<T>(value: T | null | undefined, what: string): T {
  if (value === null || value === undefined) throw new Error(`expected ${what}`);
  return value;
}

/** Distinct X-Forwarded-For-free client IPs per test keep the per-IP auth rate limit out of the way. */
let ipCounter = 10;
export const nextIp = () => `10.0.0.${ipCounter++}`;

/** Full sign-in (password + TOTP). Waits for a fresh TOTP step if the current one was already used. */
export async function signIn(env: TestEnv, username: string, client: 'web' | 'mobile' = 'mobile') {
  const ip = nextIp();
  const login = await env.app.inject({
    method: 'POST',
    url: '/api/v1/auth/login',
    payload: { username, password: PASSWORD },
    remoteAddress: ip,
  });
  if (login.statusCode !== 200) throw new Error(`login failed ${login.statusCode} ${login.body}`);
  const { mfaToken } = login.json() as { mfaToken: string };
  const secret = required(env.secrets[username], `TOTP secret for ${username}`);
  for (let attempt = 0; attempt < 3; attempt++) {
    const code = await generate({ secret });
    const r = await env.app.inject({
      method: 'POST',
      url: '/api/v1/auth/mfa/verify',
      payload: { mfaToken, code },
      headers: client === 'mobile' ? { 'x-client': 'mobile' } : {},
      remoteAddress: ip,
    });
    if (r.statusCode === 200)
      return { ...(r.json() as { accessToken: string; refreshToken?: string }), response: r };
    // Code from this 30 s step already used by an earlier sign-in of the same persona: wait for the next step.
    await new Promise((res) => setTimeout(res, 31_000 - (Date.now() % 30_000)));
  }
  throw new Error('could not complete MFA');
}
