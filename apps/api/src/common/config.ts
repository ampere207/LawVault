import { z } from 'zod';

/** Environment configuration, validated once at startup. Secrets are read here and never logged. */
const Env = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().default(3000),
  DATABASE_URL: z.string().min(1),
  REDIS_URL: z.string().min(1),
  /** Shared secret with the AI worker (P2.3); internal endpoints are off when unset. */
  AI_SERVICE_TOKEN: z.string().min(32).optional(),
  AI_SERVICE_URL: z.url().optional(),
  AI_JOBS_STREAM: z.string().default('lv.jobs'),
  /** Lifetime of a signed content link handed to the AI worker. */
  AI_CONTENT_LINK_TTL_SEC: z.coerce.number().int().min(60).default(3600),
  /** PEM Ed25519 private key path for access tokens. In dev/test an ephemeral key is generated if missing. */
  JWT_PRIVATE_KEY_PATH: z.string().optional(),
  /** 32-byte key (base64) used to encrypt TOTP secrets at rest. */
  MFA_SECRET_KEY: z.string().optional(),
  ACCESS_TOKEN_TTL_SEC: z.coerce.number().default(900),
  REFRESH_TOKEN_TTL_SEC: z.coerce.number().default(60 * 60 * 12),
  /** Web cookies use Secure; localhost dev over http is still accepted by browsers for Secure cookies. */
  COOKIE_SECURE: z.enum(['true', 'false']).default('true'),

  /**
   * Evidence storage backends (spec §10). `memory` = in-process fakes (unit/e2e tests only; refused in production);
   * `live` = Vault Transit + IPFS Cluster + S3/MinIO.
   */
  STORAGE_MODE: z.enum(['live', 'memory']).default('live'),
  VAULT_ADDR: z.string().default('http://vault:8200'),
  VAULT_TOKEN: z.string().optional(),
  VAULT_TRANSIT_MOUNT: z.string().default('transit'),
  /** Kubo RPC endpoints used for reads, tried in order. */
  IPFS_API_URLS: z.string().default('http://ipfs0:5001,http://ipfs1:5001'),
  IPFS_CLUSTER_URL: z.string().default('http://cluster0:9094'),
  /** Replication factor asked of IPFS Cluster for every evidence object (spec §10.4). */
  IPFS_REPLICATION: z.coerce.number().int().min(1).default(2),
  S3_ENDPOINT: z.string().default('http://minio:9000'),
  S3_REGION: z.string().default('us-east-1'),
  S3_BUCKET: z.string().default('lawvault-replica'),
  S3_KEY: z.string().optional(),
  S3_SECRET: z.string().optional(),
  /**
   * Default object-lock retention (GOVERNANCE mode) on the replica bucket. A development value, not a legal
   * retention schedule — see ADR-005.
   */
  S3_LOCK_DAYS: z.coerce.number().int().min(1).default(7),
  /** Quarantine directory for in-progress uploads (encrypted at rest) and LVENC1 staging files. */
  UPLOAD_DIR: z.string().default('/tmp/lawvault-uploads'),
  UPLOAD_MAX_BYTES: z.coerce
    .number()
    .int()
    .default(2 * 1024 * 1024 * 1024),
  UPLOAD_TTL_SEC: z.coerce
    .number()
    .int()
    .default(24 * 3600),

  /**
   * Ledger (spec §9). `fabric` = Fabric Gateway, one identity per org; `mock` = in-process ledger with the same core
   * rules (tests and dev without Fabric; refused in production).
   */
  LEDGER_MODE: z.enum(['fabric', 'mock']).default('fabric'),
  /** cryptogen output from blockchain/fabric/network (peer TLS CAs and each org's app user). */
  FABRIC_CRYPTO_DIR: z.string().default('/run/lawvault/fabric/crypto'),
  FABRIC_CHANNEL: z.string().default('evidence-channel'),
  FABRIC_CHAINCODE: z.string().default('lawvault'),
  /** Peer gateway endpoints per org (host:port). */
  FABRIC_PEER_POLICE: z.string().default('peer0.police.lawvault.local:7051'),
  FABRIC_PEER_FSL: z.string().default('peer0.fsl.lawvault.local:7051'),
  FABRIC_PEER_COURT: z.string().default('peer0.court.lawvault.local:7051'),
  /**
   * Cross-org transfers need an approved request once approvals exist (P3.1). Phase 1 transfers are single-step
   * (spec F2), so this stays false until then.
   */
  CUSTODY_APPROVALS: z.enum(['true', 'false']).default('false'),

  /** Ed25519 PEM key that signs QR verification tokens (spec §15.3). Dev/test: ephemeral if unset. */
  QR_SIGNING_KEY_PATH: z.string().optional(),
  /** Public verify portal origin used in QR links (`<origin>/v/<token>`). */
  VERIFY_BASE_URL: z.string().default('http://localhost:4174'),
  /** RFC 3161 time-stamping authority (P2.1). Unset: captures are ingested without a TSA token and flagged. */
  TSA_URL: z.string().optional(),
  /** CA certificate (PEM) the TSA's signing certificate must chain to. */
  TSA_CA_CERT_PATH: z.string().optional(),
  /** Enrolment codes stay valid this long. */
  DEVICE_ENROLL_TTL_SEC: z.coerce.number().int().positive().default(900),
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
