import { Writable } from 'node:stream';
import pino from 'pino';
import { describe, expect, it } from 'vitest';
import { REDACT_PATHS } from '../src/common/logger';

// Spec §20.2: "unit test that tries to log a token → asserts redaction".
describe('log redaction', () => {
  it('never writes secrets to the log stream', () => {
    const lines: string[] = [];
    const sink = new Writable({
      write(chunk, _enc, cb) {
        lines.push(String(chunk));
        cb();
      },
    });
    const log = pino({ redact: { paths: REDACT_PATHS, censor: '[REDACTED]' } }, sink);
    log.info(
      {
        req: {
          headers: {
            authorization: 'Bearer eyJhbGciOi.secret',
            cookie: 'rt=abc',
            'x-lv-service-token': 'svc-0123abcd',
          },
        },
        body: {
          password: 'hunter2',
          otp: '123456',
          refreshToken: 'rt-xyz',
          dek: 'k3y',
          content: 'evidence-bytes',
        },
      },
      'login attempt',
    );
    const out = lines.join('');
    for (const secret of [
      'eyJhbGciOi.secret',
      'rt=abc',
      'hunter2',
      '123456',
      'rt-xyz',
      'k3y',
      'evidence-bytes',
      'svc-0123abcd',
    ])
      expect(out).not.toContain(secret);
    expect(out).toContain('[REDACTED]');
    expect(out).toContain('login attempt');
  });
});
