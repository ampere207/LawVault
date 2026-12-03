# api-client-ts

orval-generated TypeScript client and TanStack Query hooks from `docs/api/openapi.yaml`, used by the web workspace
and verify portal. Regenerate with `make api-client`; never edit `src/generated` by hand.

- `src/http.ts` (hand-written) is the fetch mutator: base URL `/api/v1`, in-memory bearer token via
  `configureApi({ getAccessToken })`, `credentials: 'include'` for the httpOnly refresh cookie, `X-CSRF-Token` on
  state-changing requests, `X-Request-Id`, RFC 9457 problems → `ApiError` (`status`, stable `code`), and one retry
  after `onUnauthorized()` reports a successful silent refresh.
- Tests: `pnpm --filter @lawvault/api-client-ts test`.
