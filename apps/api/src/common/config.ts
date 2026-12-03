import { z } from 'zod';

/** Environment configuration, validated once at startup. Secrets are read here and never logged. */
const Env = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().default(3000),
  DATABASE_URL: z.string().min(1),
  REDIS_URL: z.string().min(1),
  /** PEM Ed25519 private key path for access tokens. In dev/test an ephemeral key is generated if missing. */
  JWT_PRIVATE_KEY_PATH: z.string().optional(),
  /** 32-byte key (base64) used to encrypt TOTP secrets at rest. */
  MFA_SECRET_KEY: z.string().optional(),
  ACCESS_TOKEN_TTL_SEC: z.coerce.number().default(900),
  REFRESH_TOKEN_TTL_SEC: z.coerce.number().default(60 * 60 * 12),
  /** Web cookies use Secure; localhost dev over http is still accepted by browsers for Secure cookies. */
  COOKIE_SECURE: z.enum(['true', 'false']).default('true'),
});
export type Config = z.infer<typeof Env>;

let cached: Config | undefined;
export function config(): Config {
  cached ??= Env.parse(process.env);
  return cached;
}
/** Tests swap the environment between suites. */
export function resetConfig(): void {
  cached = undefined;
}
