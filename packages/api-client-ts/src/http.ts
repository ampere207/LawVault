// The only hand-written part of the client: the fetch mutator used by every generated call.
// Access tokens are supplied by the app from memory (never localStorage, CLAUDE.md §5); the refresh token is an
// httpOnly cookie, so requests use `credentials: 'include'` and the app's refresh handler adds X-CSRF-Token.

/** RFC 9457 problem details as returned by the API (stable `code`). */
export interface ProblemDetails {
  type: string;
  title: string;
  status: number;
  code: string;
  detail?: string;
  instance?: string;
  requestId?: string;
  [extra: string]: unknown;
}

export class ApiError extends Error {
  readonly status: number;
  readonly code: string;
  readonly problem: ProblemDetails;
  constructor(problem: ProblemDetails) {
    super(problem.detail ?? problem.title);
    this.name = 'ApiError';
    this.status = problem.status;
    this.code = problem.code;
    this.problem = problem;
  }
}

export interface ApiConfig {
  /** Prefix for every path in the spec. Default `/api/v1` (same origin; Vite proxies it in dev). */
  baseUrl: string;
  /** Current in-memory access token, if signed in. */
  getAccessToken: () => string | null;
  /** CSRF token (double-submit cookie value) sent on state-changing requests. */
  getCsrfToken: () => string | null;
  /**
   * Called once when a request fails with 401. Resolve `true` after a successful silent refresh to retry the
   * request once with the new token; `false` to give up (the caller sees the ApiError).
   */
  onUnauthorized: () => Promise<boolean>;
}

let config: ApiConfig = {
  baseUrl: '/api/v1',
  getAccessToken: () => null,
  getCsrfToken: () => null,
  onUnauthorized: async () => false,
};

export function configureApi(next: Partial<ApiConfig>): void {
  config = { ...config, ...next };
}

const SAFE_METHODS = new Set(['GET', 'HEAD', 'OPTIONS']);

function newRequestId(): string {
  return globalThis.crypto.randomUUID();
}

async function toProblem(res: Response): Promise<ProblemDetails> {
  const fallback: ProblemDetails = {
    type: 'about:blank',
    title: res.statusText || 'Request failed',
    status: res.status,
    code: res.status >= 500 ? 'INTERNAL' : 'ERROR',
  };
  try {
    const body: unknown = await res.json();
    if (body && typeof body === 'object' && 'code' in body && 'status' in body)
      return { ...fallback, ...(body as Partial<ProblemDetails>) } as ProblemDetails;
  } catch {
    // Not JSON: keep the generic problem.
  }
  return fallback;
}

function buildInit(options: RequestInit): RequestInit {
  const method = (options.method ?? 'GET').toUpperCase();
  const headers = new Headers(options.headers);
  headers.set('X-Request-Id', newRequestId());
  const token = config.getAccessToken();
  if (token) headers.set('Authorization', `Bearer ${token}`);
  const csrf = config.getCsrfToken();
  if (csrf && !SAFE_METHODS.has(method)) headers.set('X-CSRF-Token', csrf);
  return { ...options, method, headers, credentials: 'include' };
}

/** Sign-in steps: a 401 here is a real authentication failure, never a reason to refresh (and refreshing from
 * /auth/refresh itself would recurse). */
const NO_REFRESH_RETRY = /^\/auth\/(login|refresh|mfa\/)/;

/**
 * Same auth, CSRF and refresh-once handling as {@link lvFetch}, but resolves with the raw `Response` — for byte
 * streams such as evidence content, which the generated JSON calls cannot read. Rejects with ApiError.
 */
export async function lvFetchRaw(url: string, options: RequestInit = {}): Promise<Response> {
  const target = `${config.baseUrl}${url}`;
  let res = await fetch(target, buildInit(options));
  if (res.status === 401 && !NO_REFRESH_RETRY.test(url) && (await config.onUnauthorized()))
    res = await fetch(target, buildInit(options));
  if (!res.ok) throw new ApiError(await toProblem(res));
  return res;
}

/** orval mutator: resolves with the parsed JSON body (or undefined for 204), rejects with ApiError. */
export async function lvFetch<T>(url: string, options: RequestInit = {}): Promise<T> {
  const res = await lvFetchRaw(url, options);
  if (res.status === 204 || res.headers.get('content-length') === '0') return undefined as T;
  return (await res.json()) as T;
}
