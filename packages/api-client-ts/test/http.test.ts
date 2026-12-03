import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { ApiError, configureApi, lvFetch, lvFetchRaw } from '../src/http.ts';

const json = (status: number, body: unknown, type = 'application/json') =>
  new Response(JSON.stringify(body), { status, headers: { 'content-type': type } });

describe('lvFetch', () => {
  const fetchMock = vi.fn<typeof fetch>();
  beforeEach(() => {
    vi.stubGlobal('fetch', fetchMock);
    configureApi({
      baseUrl: '/api/v1',
      getAccessToken: () => 'tok-1',
      getCsrfToken: () => 'csrf-1',
      onUnauthorized: async () => false,
    });
  });
  afterEach(() => {
    fetchMock.mockReset();
    vi.unstubAllGlobals();
  });

  const sent = (i = 0) => {
    const call = fetchMock.mock.calls[i];
    if (!call) throw new Error(`no fetch call ${i}`);
    return { url: call[0], init: call[1] ?? {}, headers: new Headers(call[1]?.headers) };
  };

  it('prefixes the base URL, sends the bearer token, a request id and cookies', async () => {
    fetchMock.mockResolvedValueOnce(json(200, { ok: true }));
    await expect(lvFetch('/auth/me')).resolves.toEqual({ ok: true });
    const { url, init, headers } = sent();
    expect(url).toBe('/api/v1/auth/me');
    expect(init.credentials).toBe('include');
    expect(headers.get('authorization')).toBe('Bearer tok-1');
    expect(headers.get('x-request-id')).toMatch(/^[0-9a-f-]{36}$/);
    expect(headers.has('x-csrf-token')).toBe(false); // GET: no CSRF header
  });

  it('adds the CSRF token on state-changing requests only', async () => {
    fetchMock.mockResolvedValueOnce(new Response(null, { status: 204 }));
    await expect(lvFetch('/auth/logout', { method: 'post' })).resolves.toBeUndefined();
    expect(sent().headers.get('x-csrf-token')).toBe('csrf-1');
  });

  it('omits Authorization when signed out', async () => {
    configureApi({ getAccessToken: () => null });
    fetchMock.mockResolvedValueOnce(json(200, {}));
    await lvFetch('/auth/login', { method: 'POST' });
    expect(sent().headers.has('authorization')).toBe(false);
  });

  it('turns RFC 9457 problems into ApiError with the stable code', async () => {
    fetchMock.mockResolvedValueOnce(
      json(
        423,
        {
          type: 'about:blank',
          title: 'Locked',
          status: 423,
          code: 'ACCOUNT_LOCKED',
          requestId: 'r1',
        },
        'application/problem+json',
      ),
    );
    const err = await lvFetch('/auth/login', { method: 'POST' }).catch((e: unknown) => e);
    expect(err).toBeInstanceOf(ApiError);
    expect(err).toMatchObject({ status: 423, code: 'ACCOUNT_LOCKED' });
  });

  it('falls back to a generic problem when the body is not problem JSON', async () => {
    fetchMock.mockResolvedValueOnce(new Response('upstream down', { status: 502 }));
    await expect(lvFetch('/auth/me')).rejects.toMatchObject({ status: 502, code: 'INTERNAL' });
  });

  it('retries once after a successful silent refresh', async () => {
    let token = 'expired';
    const onUnauthorized = vi.fn(async () => {
      token = 'fresh';
      return true;
    });
    configureApi({ getAccessToken: () => token, onUnauthorized });
    fetchMock
      .mockResolvedValueOnce(
        json(401, { status: 401, code: 'UNAUTHENTICATED', title: 'x', type: 'x' }),
      )
      .mockResolvedValueOnce(json(200, { id: 'u1' }));
    await expect(lvFetch('/auth/me')).resolves.toEqual({ id: 'u1' });
    expect(onUnauthorized).toHaveBeenCalledTimes(1);
    expect(sent(1).headers.get('authorization')).toBe('Bearer fresh');
  });

  it('never tries a silent refresh for sign-in steps (no recursion from /auth/refresh)', async () => {
    const onUnauthorized = vi.fn(async () => true);
    configureApi({ onUnauthorized });
    for (const url of ['/auth/refresh', '/auth/login', '/auth/mfa/verify']) {
      fetchMock.mockResolvedValueOnce(
        json(401, { status: 401, code: 'REFRESH_INVALID', title: 'x', type: 'x' }),
      );
      await expect(lvFetch(url, { method: 'POST' })).rejects.toMatchObject({ status: 401 });
    }
    expect(onUnauthorized).not.toHaveBeenCalled();
  });

  it('does not retry when the refresh fails', async () => {
    fetchMock.mockResolvedValueOnce(
      json(401, { status: 401, code: 'UNAUTHENTICATED', title: 'x', type: 'x' }),
    );
    await expect(lvFetch('/auth/me')).rejects.toMatchObject({ code: 'UNAUTHENTICATED' });
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it('lvFetchRaw returns the raw response for byte streams, with the same auth and refresh handling', async () => {
    let token = 'old';
    configureApi({
      getAccessToken: () => token,
      onUnauthorized: async () => ((token = 'new'), true),
    });
    fetchMock
      .mockResolvedValueOnce(
        json(401, { code: 'UNAUTHENTICATED', status: 401, title: 'x', type: 'about:blank' }),
      )
      .mockResolvedValueOnce(
        new Response(new Uint8Array([1, 2, 3]), {
          status: 200,
          headers: { 'x-evidence-sha256': 'abc' },
        }),
      );
    const res = await lvFetchRaw('/evidence/e1/content');
    expect(res.headers.get('x-evidence-sha256')).toBe('abc');
    expect(new Uint8Array(await res.arrayBuffer())).toEqual(new Uint8Array([1, 2, 3]));
    expect(sent(1).headers.get('authorization')).toBe('Bearer new');

    fetchMock.mockResolvedValueOnce(
      json(409, { type: 'about:blank', title: 'x', status: 409, code: 'INTEGRITY_MISMATCH' }),
    );
    await expect(lvFetchRaw('/evidence/e1/content')).rejects.toMatchObject({
      code: 'INTEGRITY_MISMATCH',
    });
  });
});
