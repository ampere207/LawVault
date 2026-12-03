# @lawvault/api

NestJS (Fastify adapter) API — the **only** component clients can reach (spec §6.2, §11).

P1.0 ships the skeleton: `GET /api/v1/health`, pino logging with secret redaction, `X-Request-Id`
propagation, and an RFC 9457 problem-details filter. Domain modules (`auth`, `cases`, `evidence`, `custody`, …),
`PolicyService` and the ports (`LedgerPort`, `StoragePort`, `KeyPort`, …) arrive from P1.1.

```bash
pnpm --filter @lawvault/api test     # vitest + supertest
pnpm --filter @lawvault/api build && pnpm --filter @lawvault/api start
```
