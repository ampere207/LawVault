import { config } from './common/config';
import 'reflect-metadata';
import type { IncomingMessage } from 'node:http';
import { NestFactory } from '@nestjs/core';
import { FastifyAdapter, type NestFastifyApplication } from '@nestjs/platform-fastify';
import { Logger } from 'nestjs-pino';
import fastifyCookie from '@fastify/cookie';
import fastifyRateLimit from '@fastify/rate-limit';
import { AppModule } from './app.module';
import { REQUEST_ID_HEADER, requestId } from './common/logger';

export const API_PREFIX = 'api/v1';

// Case data must not sit in shared or browser caches; responses are never framed or sniffed.
export const SECURITY_HEADERS: ReadonlyArray<readonly [string, string]> = [
  ['x-content-type-options', 'nosniff'],
  ['x-frame-options', 'DENY'],
  ['content-security-policy', "default-src 'none'; frame-ancestors 'none'"],
  ['referrer-policy', 'no-referrer'],
  ['cache-control', 'no-store'],
  ['cross-origin-opener-policy', 'same-origin'],
];

function trustedProxies(): string[] | false {
  const list = config()
    .TRUST_PROXY.split(',')
    .map((p) => p.trim())
    .filter(Boolean);
  return list.length ? list : false;
}

export async function createApp(opts: { logger?: boolean } = {}): Promise<NestFastifyApplication> {
  const adapter = new FastifyAdapter({
    // Only named proxy addresses (dev TLS proxy) may set X-Forwarded-*; never "trust everyone".
    trustProxy: trustedProxies(),
    // Signed QR tokens travel as a path parameter (/public/verify/{token}, ~240 chars).
    maxParamLength: 1500,
    genReqId: (req: IncomingMessage) => requestId(req),
  });
  // Propagate X-Request-Id (spec §11.1): echo it to the client and expose it to the pino-http logger.
  adapter.getInstance().addHook('onRequest', (req, reply, done) => {
    (req.raw as typeof req.raw & { id?: string }).id = req.id;
    void reply.header(REQUEST_ID_HEADER, req.id);
    done();
  });
  // Baseline security headers on every API response (security checklist, spec §11.1). Routes that set their own
  // value (evidence and dossier downloads) keep it. The API serves JSON and files only, never pages to frame.
  adapter.getInstance().addHook('onSend', (_req, reply, payload, done) => {
    for (const [name, value] of SECURITY_HEADERS) {
      if (!reply.hasHeader(name)) void reply.header(name, value);
    }
    done(null, payload);
  });
  // tus PATCH bodies are raw byte streams: hand the stream to the upload handler unparsed (it enforces limits).
  adapter
    .getInstance()
    .addContentTypeParser('application/offset+octet-stream', (_req, payload, done) => {
      done(null, payload);
    });
  // AI worker derivative uploads (P2.3) are raw bytes too; the handler enforces its own size limit.
  adapter.getInstance().addContentTypeParser('application/octet-stream', (_req, payload, done) => {
    done(null, payload);
  });
  const app = await NestFactory.create<NestFastifyApplication>(AppModule, adapter, {
    bufferLogs: true,
  });
  await app.register(fastifyCookie);
  // Global rate limit off; auth routes opt in with a strict per-route limit (spec §11.1).
  await app.register(fastifyRateLimit, { global: false });
  if (opts.logger !== false) app.useLogger(app.get(Logger));
  app.setGlobalPrefix(API_PREFIX);
  app.enableShutdownHooks();
  return app;
}
