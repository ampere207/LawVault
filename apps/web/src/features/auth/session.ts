// Web session (spec §11.2, §19.10): the access token and user live in memory only — never localStorage. The
// refresh token is an httpOnly cookie the SPA cannot read; a silent refresh (cookie + X-CSRF-Token) restores the
// session after a reload.
import {
  authLogout,
  authRefresh,
  configureApi,
  type AuthUser,
  type Role,
  type TokenResponse,
} from '@lawvault/api-client-ts';
import { create } from 'zustand';

export type SessionStatus = 'unknown' | 'signedIn' | 'signedOut';

interface SessionState {
  status: SessionStatus;
  accessToken: string | null;
  user: AuthUser | null;
}

/** Not persisted on purpose. */
export const useSession = create<SessionState>(() => ({
  status: 'unknown',
  accessToken: null,
  user: null,
}));

export const CSRF_COOKIE = 'lv_csrf';

export function readCookie(
  name: string,
  cookie = typeof document === 'undefined' ? '' : document.cookie,
): string | null {
  for (const part of cookie.split(';')) {
    const [k, ...v] = part.trim().split('=');
    if (k === name) return decodeURIComponent(v.join('='));
  }
  return null;
}

export function setSignedIn(t: TokenResponse): void {
  useSession.setState({ status: 'signedIn', accessToken: t.accessToken, user: t.user });
}

export function setSignedOut(): void {
  useSession.setState({ status: 'signedOut', accessToken: null, user: null });
}

let inflight: Promise<boolean> | null = null;

/** Single-flight silent refresh: concurrent 401s share one request (a reused refresh token revokes the session). */
export function refreshSession(): Promise<boolean> {
  inflight ??= authRefresh({})
    .then((t) => {
      setSignedIn(t);
      return true;
    })
    .catch(() => {
      setSignedOut();
      return false;
    })
    .finally(() => {
      inflight = null;
    });
  return inflight;
}

/** Resolves the session once per page load (route guards call this). */
export async function ensureSession(): Promise<SessionStatus> {
  if (useSession.getState().status === 'unknown') await refreshSession();
  return useSession.getState().status;
}

/**
 * Ends the session. Always forgets it locally; resolves `false` when the server could not confirm the revocation
 * (the server session then lapses with its refresh-token lifetime).
 */
export async function signOut(): Promise<boolean> {
  try {
    await authLogout();
    return true;
  } catch {
    return false;
  } finally {
    setSignedOut();
  }
}

export function hasRole(user: AuthUser | null, ...roles: Role[]): boolean {
  return !!user && user.roles.some((r) => roles.includes(r));
}

/** Wires the generated client to this session. Called once at startup. */
export function installApiAuth(): void {
  configureApi({
    getAccessToken: () => useSession.getState().accessToken,
    getCsrfToken: () => readCookie(CSRF_COOKIE),
    onUnauthorized: refreshSession,
  });
}

/** Only same-app paths are accepted as post-login destinations (no open redirects). */
export function safeRedirect(target: unknown): string {
  return typeof target === 'string' &&
    target.startsWith('/') &&
    !target.startsWith('//') &&
    !target.startsWith('/login')
    ? target
    : '/';
}
