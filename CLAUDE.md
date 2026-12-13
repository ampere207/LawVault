# CLAUDE.md — LawVault

LawVault is a blockchain-secured, AI-assisted digital evidence management and investigation support system (B.E. final-year project, JSS STU Mysuru, 2026–27). It has a **Flutter mobile app** (Android first, then iOS) for field officers, a **React + TypeScript web workspace** for investigators, FSL, supervisors and the court, a NestJS API, a Python AI service, a Hyperledger Fabric network with Go chaincode, a Solidity anchor contract, and a static verify portal.

**The full specification is `docs/lawvault_specs.md`. It is the source of truth.** This file covers how to work. The spec covers what to build.

---

## 1. Every session starts like this
1. Read `docs/PROGRESS.md` to find the current phase, milestone, and the last thing done.
2. Read the spec sections for that milestone (§0 maps sections to areas; §24 lists milestones and acceptance criteria). Always re-read **§4 Non-negotiable principles**.
3. Before writing code for a new milestone, write a short plan (files to touch, tests to add, risks). Use plan mode for anything larger than a small fix.
4. Work in small, verifiable steps. Run the relevant tests after each step.
5. Before ending: update `docs/PROGRESS.md` (done / in progress / next / blockers / decisions), make sure `make test` passes for touched packages, and commit with a Conventional Commit message.

## 2. Non-negotiables (summary of spec §4; a violation is a bug)
- Evidence files never go on any blockchain. The ledger holds IDs, SHA-256 hashes, CIDs, minimal metadata, events and approvals. Sensitive fields go in Private Data Collections or off-chain.
- Originals are never modified. Every transform creates a hashed **derivative** with `DERIVED_FROM` and a provenance record.
- Custody and audit records are append-only. Fix mistakes with `CORRECTION` events. Never UPDATE or DELETE them.
- Authorization is enforced in the API service layer through `PolicyService`, not only in the UI. Every sensitive endpoint has negative tests.
- Reading content needs both access authorization **and** a policy-checked key release (Vault).
- No secrets, tokens, OTPs, DEKs or evidence content in logs. Log decisions only.
- AI output is a **lead**: say "suggested" or "flagged for review", never "proven", "fake" or "guilty". Show model, version, confidence, reasons and limits.
- Keep the three truth levels visually distinct everywhere: observed fact, algorithmic suggestion, human-confirmed (spec §19.4).
- Every timestamp carries its source and uncertainty. Device time and GPS are claims, not proof. Missing data is shown, never inferred.
- The copilot is read-only and permission-scoped. Evidence text is untrusted input and can never trigger actions.
- Retries must be idempotent (sync, uploads, ledger submissions).
- Availability ≠ integrity. Outage, missing object and hash mismatch are different states. A failed hash is escalated, never overwritten.

## 3. Never invent facts
Items marked `[VERIFY]` in the spec (BlockFECS thresholds and formulas, legal section text, the §63 Schedule fields, library versions, attestation root certificates) must come from the primary source. If you can't get the source, stop and ask, or write an ADR stating the assumption. Never fill a `[VERIFY]` from memory. Legal citations must exist in the ingested, versioned corpus.

## 4. Architecture rules
- Monorepo layout is in spec §7. Don't create top-level folders outside it without an ADR.
- External systems sit behind ports: `LedgerPort`, `StoragePort`, `KeyPort`, `AnchorPort`, `TsaPort`, `LLMPort`, `GraphPort`. Feature code never imports Fabric, IPFS, Vault or LLM SDKs directly.
- `MockLedger` must enforce the same rules as the chaincode. Acceptance tests must also pass against real Fabric.
- The API is the only public entry point. The AI service is internal, requires a signed scope token, and filters every query by the token's case IDs.
- Contracts: zod schemas → OpenAPI (`docs/api/openapi.yaml`) → generated Dart client (mobile) and TS client + TanStack Query hooks (web) via `make api-client`. Never hand-write DTOs in either client.
- Business change and ledger write use the **outbox** pattern (one DB transaction). Chaincode uses tx timestamps, never `time.Now()`.
- Canonical JSON (RFC 8785 JCS) for anything hashed or signed. SHA-256 is always computed streaming.

## 5. Per-stack conventions
**Flutter mobile (`apps/mobile`)**: no Flutter web build. Riverpod (codegen), go_router with role guards, freezed + json_serializable, dio generated client, drift + SQLCipher for offline data. Feature-first `features/<x>/{data,domain,presentation}`. Keep business logic out of widgets. Run hashing and crypto in isolates. Use **only** design-system tokens and components (`core/design_system`). No raw `Colors.*`, hard-coded sizes or ad-hoc fonts. Fonts are bundled (the app works offline). Every screen has loading, empty, error, offline and permission-denied states. Respect the mobile/web feature split in spec §19.5. Add golden tests for design-system components.
**React web (`apps/web`)**: React 19 + TS strict + Vite. TanStack Router (file-based, guarded), TanStack Query through the orval-generated hooks in `packages/api-client-ts` (no fetching in `useEffect`), Zustand only for UI state, Tailwind v4 themed from generated tokens (no arbitrary hex values), re-skinned Radix/shadcn primitives in `components/ui`, design-system components in `components/ds`, Motion for animation, Cytoscape.js for the graph, react-leaflet for maps, TanStack Table + Virtual for big tables. Hash files in a Web Worker via `packages/lv-crypto-ts`. Keep access tokens in memory only, never in localStorage. Never use `dangerouslySetInnerHTML`; evidence and OCR text render as plain text. No optimistic updates for custody or approval actions. Every design-system component gets a Storybook story. Tests use Vitest + RTL and Playwright (e2e, screenshots, axe).
**Shared**: hashing, JCS, Merkle and QR-token logic exists in Dart and TS (and Go/Python where needed). All implementations must pass the same files in `packages/contracts/test-vectors/`.
**NestJS (`apps/api`)**: TypeScript strict, modules per domain, Prisma, RFC 9457 errors with stable `code`, `Idempotency-Key` on create POSTs, cursor pagination, pino with redaction, request IDs propagated. Tests use Vitest/Jest and supertest + testcontainers.
**Python (`services/ai`)**: Python 3.12, uv, FastAPI, pydantic v2, ruff + mypy. Every analysis writes a provenance record. Models are pinned in `models/registry.yaml` with weight SHA-256. Use deterministic seeds. Job handlers are idempotent.
**Go chaincode (`blockchain/fabric/chaincode/lawvault`)**: fabric-contract-api-go, strict input validation, MSP checks, state-transition checks, chaincode events `lv.<Type>`, deterministic JSON, tests for every function and every rejection path.
**Solidity (`blockchain/anchor`)**: Foundry, minimal contract, tests. Never commit keys.

## 6. UI quality bar
The design system is "Midnight Ledger" (spec §19): Fraunces / Inter / JetBrains Mono, brass accent, state colours for verified/mismatch/pending, violet for AI suggestions. Build the signature components first (HashGlyph, IntegritySeal, CustodyChain, TimeClaimChip, ConfidenceMeter, EvidenceCard) in **both** clients from the same tokens. Show them in Storybook (web) and the `/dev/gallery` route (mobile). Both apps must look like one product. Check WCAG AA contrast. Honor reduced motion. When you build a screen, compare it against the spec's screen inventory and states, and check it at the right sizes before calling it done: phone and tablet for Flutter; 1024, 1440 and 1920 px for web.

## 7. Testing & definition of done
A milestone task is done only when:
- its acceptance criteria in spec §24 are demonstrably met (test output, or a script in `scripts/` that shows it),
- unit tests and the relevant negative/security tests pass,
- lint, format and typecheck are clean,
- OpenAPI and both generated clients are regenerated if the API changed,
- `docs/PROGRESS.md` is updated, and an ADR is added if anything deviated from the spec.
Don't mark work complete with failing or skipped tests. Don't weaken a test to make it pass.

## 7a. Speed rules
- While iterating, run **only the tests affected by the change** (e.g. one Vitest file, one Flutter test, one pytest module). Run the **full suites only before each commit**.
- **Skip screenshot / golden visual reviews unless a UI actually changed.**

## 8. Commands (keep the Makefile authoritative; update this list when targets change)
```
make bootstrap | make up | make down | make fabric-up | make fabric-down | make fabric-reset
make seed | make demo | make test | make e2e | make test-cc | make test-mobile | make test-web | make api-client
make web-dev | make storybook | make mobile-run | make mobile-sync | make mobile-apk | make mobile-goldens | make test-mobile-goldens
make lint | make format | make tokens | make ps | make ollama-up | make vault-check | make alerts-check
make sim-tamper | make sim-outage | make sim-missing | make sim-corrupt | make sim-insider
make anchor-now | make eval-E1 … make eval-E10 | make eval-e8 E8_SET=draft
make tls-ca | make ai-worker-up | make ai-worker-down | make analysis-check | make neo4j-profile | make storage-orphans
Web: cd apps/web && pnpm dev   |   Mobile: Android build/run/goldens go through Windows Flutter (ADR-002) — use the make targets above
```

## 9. Git
Conventional Commits with scopes `mobile, web, api, ai, cc, anchor, portal, infra, docs, eval`. **No feature branches: commit and push directly to `main`**. Do **not** add `Co-Authored-By` or any AI attribution lines to commit messages or PRs (one or more commits per milestone, pushed when its tests pass). Small commits. Never commit `.env`, keys, wallets, TOTP secrets, model weights or real evidence. `gitleaks` runs pre-commit.

## 10. When unsure
Prefer asking over guessing for: scope changes, anything legal, research targets and thresholds, and destructive operations (dropping volumes, resetting the Fabric network that has demo data). For routine engineering choices, pick the option most consistent with the spec, note it in PROGRESS.md, and continue.

## 11. Honesty in outputs
Code comments, UI copy, docs and report text must never overclaim. Blockchain shows that registered bytes haven't changed since registration, not that content is truthful. A dossier supports court-readiness but doesn't guarantee admissibility. IPFS needs pinning and replication to be available. Revocation can't erase plaintext that was already downloaded.
