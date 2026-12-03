import type { AuthUser, TokenResponse } from '@lawvault/api-client-ts';
import { vi } from 'vitest';

export interface Call {
  method: string;
  path: string;
  headers: Headers;
  body: unknown;
}

type Reply = { status: number; body?: unknown };
type Handler = (call: Call) => Reply | Promise<Reply>;

/**
 * Stubs global fetch with a tiny router keyed by "METHOD /path" (path without the /api/v1 prefix). Records every
 * call so tests can assert on what the client actually sent. Unknown routes fail loudly.
 */
export function mockApi(routes: Record<string, Handler | Reply>) {
  const calls: Call[] = [];
  const fetchMock = vi.fn(async (input: RequestInfo | URL, init: RequestInit = {}) => {
    const url = typeof input === 'string' ? input : input.toString();
    const path = url.replace(/^.*\/api\/v1/, '');
    const method = (init.method ?? 'GET').toUpperCase();
    const call: Call = {
      method,
      path,
      headers: new Headers(init.headers),
      body: typeof init.body === 'string' ? JSON.parse(init.body) : undefined,
    };
    calls.push(call);
    const route = routes[`${method} ${path}`];
    if (!route) throw new Error(`unmocked ${method} ${path}`);
    const reply = typeof route === 'function' ? await route(call) : route;
    if (reply.status === 204) return new Response(null, { status: 204 });
    const problem = reply.status >= 400;
    return new Response(JSON.stringify(reply.body ?? {}), {
      status: reply.status,
      headers: { 'content-type': problem ? 'application/problem+json' : 'application/json' },
    });
  });
  vi.stubGlobal('fetch', fetchMock);
  return { calls, fetchMock };
}

export const problem = (status: number, code: string) => ({
  status,
  body: { type: 'about:blank', title: code, status, code },
});

export const AUTH_USER: AuthUser = {
  id: '0193a1b2-0000-7000-8000-000000000001',
  username: 'asha.admin',
  name: 'Asha Rao',
  org: 'POLICE',
  roles: ['SYSTEM_ADMIN'],
};

export const TOKENS: TokenResponse = { accessToken: 'access-1', expiresIn: 900, user: AUTH_USER };
