# ADR-001: Two clients — React web workspace, Flutter mobile field app

- **Status:** Accepted
- **Date:** 2026-12-03
- **Milestone:** P1.0
- **Spec sections affected:** §5.1, §5.2, §7, §19.5

> Earlier drafts and the P1.0 kickoff prompt also referred to this record as `001-flutter-for-web.md`.
> There is a single ADR-001; it records that Flutter is **not** used for the web.

## Context

The synopsis/PPT specify **React (web) + Flutter (mobile)**. The two clients have very different jobs:

- **Field app:** offline capture, hardware-backed signing (Android Keystore/StrongBox, iOS Secure Enclave),
  encrypted local queue, background sync, camera/audio/GPS. Flutter is strong here.
- **Investigator workspace:** dense desktop UI — evidence graph (Cytoscape.js), maps (react-leaflet),
  virtualised 10k-row tables, PDF/video viewers, keyboard-driven review queues, dossier builder. The React
  ecosystem is strongest here, and it shares TypeScript/zod contracts with the NestJS API.

A single Flutter codebase for both (Flutter web) was considered and rejected (see below).

## Decision

- **Mobile:** Flutter (stable, Dart 3), Android first, iOS second. **No Flutter web build.**
- **Web:** React 19 + TypeScript strict + Vite SPA.
- Feature split per spec §19.5: capture/device signing only on mobile; heavy analysis views only on web;
  shared views (cases, evidence detail, custody, approvals, alerts, tasks, map, copilot) on both, built web-first.

Costs of two UI codebases are contained by:

1. **One visual language** — `packages/design-tokens/tokens.json` generates CSS variables, the Tailwind v4
   theme and Dart `LvTokens`. Signature components have one behavioural spec and two implementations;
   parity is checked by Playwright screenshots (web) and Flutter golden tests (mobile).
2. **One API contract** — both clients generated from `docs/api/openapi.yaml` (orval for TS, openapi-generator
   dart-dio for Dart). No hand-written DTOs.
3. **One crypto behaviour** — SHA-256, JCS, Merkle and QR-token logic in TS (`packages/lv-crypto-ts`) and Dart
   (`apps/mobile/lib/core/crypto`), both validated by `packages/contracts/test-vectors/`.

## Consequences

- Positive: each client uses the toolkit best suited to its job; the web reuses API types directly.
- Negative: two UI implementations of each shared component; mitigated by shared tokens, shared
  behavioural specs and screenshot/golden parity checks.
- Web uploads have no hardware key: they are `source=WEB_UPLOAD`, server-attested, with a distinct
  provenance badge.

## Alternatives considered

- **Flutter for web and mobile:** one codebase, but weaker fit for the graph/map/table-heavy workspace,
  heavier initial load, weaker accessibility/SEO-style semantics, and it would not match the synopsis.
- **React Native for mobile:** shares TS, but hardware-key signing, encrypted offline DB and background sync
  are a better-trodden path in Flutter for this team, and the synopsis specifies Flutter.
