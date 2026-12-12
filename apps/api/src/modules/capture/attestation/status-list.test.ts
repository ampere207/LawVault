import { afterEach, describe, expect, it, vi } from 'vitest';
import { AttestationStatusList } from './status-list';

vi.mock('../../../common/config', () => ({
  config: () => ({ ATTESTATION_STATUS_URL: 'https://example.test/attestation/status' }),
}));

const answer = (body: unknown, init: ResponseInit = {}) =>
  new Response(JSON.stringify(body), { status: 200, ...init });

describe('Google attestation status list', () => {
  afterEach(() => vi.restoreAllMocks());

  it('reads the entries and caches them for the Cache-Control max-age (at most a day)', async () => {
    const s = new AttestationStatusList();
    const f = vi
      .fn()
      .mockResolvedValue(
        answer(
          { entries: { '1a2b': { status: 'REVOKED' } } },
          { headers: { 'cache-control': 'max-age=600' } },
        ),
      );
    s.fetchFn = f;
    expect(await s.get(0)).toEqual({ '1a2b': { status: 'REVOKED' } });
    expect(await s.get(599_000)).toEqual({ '1a2b': { status: 'REVOKED' } });
    expect(f).toHaveBeenCalledTimes(1);
    await s.get(601_000);
    expect(f).toHaveBeenCalledTimes(2);
  });

  it('is null when the list cannot be read, so revocation is reported as not checked', async () => {
    for (const fail of [
      () => Promise.reject(new TypeError('fetch failed')),
      () => Promise.resolve(new Response('nope', { status: 503 })),
      () => Promise.resolve(new Response('not json')),
      () => Promise.resolve(answer({ something: 'else' })),
    ]) {
      const s = new AttestationStatusList();
      s.fetchFn = fail as typeof fetch;
      expect(await s.get(0)).toBeNull();
    }
  });

  it('keeps using the last list it read when a refresh fails', async () => {
    const s = new AttestationStatusList();
    s.fetchFn = vi.fn().mockResolvedValueOnce(answer({ entries: { ff: { status: 'SUSPENDED' } } }));
    await s.get(0);
    s.fetchFn = vi.fn().mockRejectedValue(new TypeError('fetch failed'));
    expect(await s.get(2 * 86_400_000)).toEqual({ ff: { status: 'SUSPENDED' } });
  });
});
