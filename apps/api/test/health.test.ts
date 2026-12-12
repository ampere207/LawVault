import type { NestFastifyApplication } from '@nestjs/platform-fastify';
import request from 'supertest';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startEnv, type TestEnv } from './support/env';

describe('GET /api/v1/health', () => {
  let app: NestFastifyApplication;
  let env: TestEnv;

  beforeAll(async () => {
    env = await startEnv();
    app = env.app;
  }, 240_000);
  afterAll(async () => env?.stop());

  it('reports the API as up', async () => {
    const res = await request(app.getHttpServer()).get('/api/v1/health').expect(200);
    expect(res.body.status).toBe('ok');
    expect(res.body.info.api.status).toBe('up');
  });

  it('propagates a well-formed X-Request-Id and generates one otherwise', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/health')
      .set('x-request-id', 'req-12345678')
      .expect(200);
    expect(res.headers['x-request-id']).toBe('req-12345678');
    const bad = await request(app.getHttpServer())
      .get('/api/v1/health')
      .set('x-request-id', 'bad id; drop')
      .expect(200);
    expect(bad.headers['x-request-id']).toMatch(/^[0-9a-f-]{36}$/);
  });

  it('sends the baseline security headers, including on errors', async () => {
    for (const path of ['/api/v1/health', '/api/v1/nope']) {
      const res = await request(app.getHttpServer()).get(path);
      expect(res.headers['x-content-type-options']).toBe('nosniff');
      expect(res.headers['x-frame-options']).toBe('DENY');
      expect(res.headers['content-security-policy']).toContain("frame-ancestors 'none'");
      expect(res.headers['referrer-policy']).toBe('no-referrer');
      expect(res.headers['cache-control']).toContain('no-store');
      expect(res.headers['access-control-allow-origin']).toBeUndefined();
    }
  });

  it('returns RFC 9457 problem details for unknown routes', async () => {
    const res = await request(app.getHttpServer()).get('/api/v1/nope').expect(404);
    expect(res.headers['content-type']).toContain('application/problem+json');
    expect(res.body).toMatchObject({ status: 404, code: 'NOT_FOUND' });
    expect(res.body.requestId).toBeTruthy();
  });
});
