import type { Params } from 'nestjs-pino';
import { randomUUID } from 'node:crypto';
import type { IncomingMessage } from 'node:http';

/**
 * Paths that must never reach logs (CLAUDE.md §2, spec §20.2): tokens, passwords, OTPs, keys, file contents.
 * Log decisions, never secrets. A unit test asserts these are redacted.
 */
export const REDACT_PATHS = [
  'req.headers.authorization',
  'req.headers.cookie',
  'req.headers["x-api-key"]',
  // Shared API ↔ AI service secret on the internal endpoints.
  'req.headers["x-lv-service-token"]',
  'res.headers["set-cookie"]',
  '*.password',
  '*.passwordHash',
  '*.otp',
  '*.totp',
  '*.mfaCode',
  '*.token',
  '*.accessToken',
  '*.refreshToken',
  '*.dek',
  '*.dekWrapped',
  '*.privateKey',
  '*.secret',
  '*.content',
];

export const REQUEST_ID_HEADER = 'x-request-id';

export function requestId(req: IncomingMessage): string {
  const incoming = req.headers[REQUEST_ID_HEADER];
  const id = Array.isArray(incoming) ? incoming[0] : incoming;
  // Accept a caller-provided ID only if it looks like an opaque token (no log injection).
  return id && /^[A-Za-z0-9._-]{8,128}$/.test(id) ? id : randomUUID();
}

export const loggerParams: Params = {
  pinoHttp: {
    level: process.env.LOG_LEVEL ?? 'info',
    // Fastify assigns the ID first (see bootstrap.ts) and stores it on the raw request.
    genReqId: (req) => (req as IncomingMessage & { id?: string }).id ?? requestId(req),
    redact: { paths: REDACT_PATHS, censor: '[REDACTED]' },
    customProps: () => ({ service: 'api' }),
  },
};
