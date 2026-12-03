import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { authMe } from '@lawvault/api-client-ts';
import { AUTH_USER, mockApi, problem, TOKENS } from '@/test-utils/api';
import {
  ensureSession,
  hasRole,
  installApiAuth,
  readCookie,
  refreshSession,
  safeRedirect,
  setSignedOut,
  signOut,
  useSession,
} from './session';

beforeEach(() => {
  useSession.setState({ status: 'unknown', accessToken: null, user: null });
  installApiAuth();
});
afterEach(() => {
  vi.unstubAllGlobals();
  document.cookie = 'lv_csrf=; expires=Thu, 01 Jan 1970 00:00:00 GMT; path=/';
});

describe('session helpers', () => {
  it('reads a cookie value by exact name', () => {
    expect(readCookie('lv_csrf', 'a=1; lv_csrf=abc%3D; lv_csrf_x=no')).toBe('abc=');
    expect(readCookie('missing', 'a=1')).toBeNull();
  });

  it('only accepts same-app redirect targets', () => {
    expect(safeRedirect('/cases?x=1')).toBe('/cases?x=1');
    expect(safeRedirect('//evil.example/')).toBe('/');
    expect(safeRedirect('https://evil.example/')).toBe('/');
    expect(safeRedirect('/login')).toBe('/');
    expect(safeRedirect(undefined)).toBe('/');
  });

  it('checks roles', () => {
    expect(hasRole({ ...AUTH_USER, roles: ['SYSTEM_ADMIN'] }, 'SYSTEM_ADMIN')).toBe(true);
    expect(hasRole({ ...AUTH_USER, roles: ['INVESTIGATOR'] }, 'SYSTEM_ADMIN')).toBe(false);
    expect(hasRole(null, 'SYSTEM_ADMIN')).toBe(false);
  });
});

describe('silent refresh', () => {
  it('restores the session from the cookie, sending the CSRF header', async () => {
    document.cookie = 'lv_csrf=csrf-1; path=/';
    const { calls } = mockApi({ 'POST /auth/refresh': { status: 200, body: TOKENS } });
    await expect(ensureSession()).resolves.toBe('signedIn');
    expect(useSession.getState()).toMatchObject({ accessToken: 'access-1', user: AUTH_USER });
    expect(calls[0]?.headers.get('x-csrf-token')).toBe('csrf-1');
    // Never written to storage.
    expect(JSON.stringify({ ...localStorage })).not.toContain('access-1');
    expect(JSON.stringify({ ...sessionStorage })).not.toContain('access-1');
  });

  it('is single-flight: concurrent callers share one refresh request', async () => {
    const { calls } = mockApi({ 'POST /auth/refresh': { status: 200, body: TOKENS } });
    await Promise.all([refreshSession(), refreshSession(), refreshSession()]);
    expect(calls.filter((c) => c.path === '/auth/refresh')).toHaveLength(1);
  });

  it('signs out when the refresh is rejected', async () => {
    mockApi({ 'POST /auth/refresh': problem(401, 'REFRESH_INVALID') });
    await expect(ensureSession()).resolves.toBe('signedOut');
    expect(useSession.getState().accessToken).toBeNull();
  });

  it('retries an API call once with the refreshed token after a 401', async () => {
    useSession.setState({ status: 'signedIn', accessToken: 'expired', user: AUTH_USER });
    const { calls } = mockApi({
      'GET /auth/me': (c) =>
        c.headers.get('authorization') === 'Bearer access-1'
          ? { status: 200, body: { id: AUTH_USER.id } }
          : problem(401, 'UNAUTHENTICATED'),
      'POST /auth/refresh': { status: 200, body: TOKENS },
    });
    await expect(authMe()).resolves.toEqual({ id: AUTH_USER.id });
    expect(calls.map((c) => `${c.method} ${c.path}`)).toEqual([
      'GET /auth/me',
      'POST /auth/refresh',
      'GET /auth/me',
    ]);
  });

  it('forgets the session on sign-out even if the server call fails', async () => {
    useSession.setState({ status: 'signedIn', accessToken: 'access-1', user: AUTH_USER });
    mockApi({ 'POST /auth/logout': { status: 500 }, 'POST /auth/refresh': problem(401, 'X') });
    await expect(signOut()).resolves.toBe(false);
    expect(useSession.getState()).toMatchObject({ status: 'signedOut', accessToken: null });
    setSignedOut();
  });
});
