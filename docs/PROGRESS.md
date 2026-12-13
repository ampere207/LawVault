# LawVault — Progress

> Living checklist. Update at the end of every session: done / in progress / next / blockers / decisions.
> Milestones and acceptance criteria: spec §24.

## Current position

- **Phase:** 4 — Copilot & validation (started 2026-12-08)
- **Milestone:** P3.1, P3.2 done 2026-12-07; P3.3: all six Acts and NCRB old→new tables loaded 2026-12-08; only
  E8 (gold questions need legal input) left. P3.4 done 2026-12-08 (browser review done
  2026-12-12). P3.5 Dossier, P3.6 Public anchoring and P3.7 Resilience monitor done 2026-12-08. Phase 3
  milestones done apart from E8. **Phase 4** started 2026-12-08: P4.1 Copilot done (E9: 0 isolation failures with
  both the extractive engine and local qwen2.5:3b). P4.2 Insider-threat alerts done 2026-12-12 (`make
sim-insider`). P4.3: E4, E5 and E6 done 2026-12-12. P4.4 hardening, review, demo script and `make demo` done 2026-12-12; the Android phone runs (§3.4
  journeys, E7 airplane-mode/force-stop check, on-device APK) were done by the maintainer (reported
  2026-12-12), so P4.4 is accepted. **iOS is out of scope** (maintainer decision 2026-12-12). Open work plan (2026-12-13) steps 1–8 done the same day; what is left waits on maintainer decisions (below).
- **Process (2026-12-03, maintainer request):** speed first — only this file is kept current; full test suites run at the end of each phase, typecheck before each commit.
- **Branch:** `main` (no feature branches)
- **Handoff:** see `docs/HANDOFF.md` for the detailed done/left list and known issues.

## Open work plan (2026-12-13)

Agreed list after the Android runs were done and iOS was dropped. Size: S ≈ under an hour, M ≈ a few hours, L ≈ a
day. Each step ends with its tests, PROGRESS entry and commit; full suites before each push.

**Waiting on the maintainer (decisions, not work):**

- ~~Two approvers for external transfers~~ — **decided yes 2026-12-13**: `make demo` sets TRANSFER to 2
  approvers (spec §11.4 demo config) and shows one approval keeping it pending and a second supervisor approving.
- Retention period for the S3 object lock: a legal decision. Today it is a dev value of 7 days.
- E8 gold answers: the drafted set needs review by someone with legal knowledge before it counts as gold.

**Step 1: live stack (S)** — done 2026-12-13 (see session log)

1. Redeploy the chaincode with `make fabric-up` (lifecycle upgrade to the next sequence; ledgers and demo data
   stay). First check which Go version the peer's builder uses. The standard-library fixes only land if it is
   patched; otherwise this is recorded as still open.
2. Live checks without a sign-in, using a script inside the API container:
   - run one anchor batch and confirm the 11 audit roots become `AUDIT_BATCH` leaves;
   - run the OpenTimestamps upgrade once;
   - verify every audit batch against Fabric (chain, root, ledger record).
3. Create one approval with a stricter policy on real Fabric, check the ledger stores it, then put the policy
   back.

**Step 2: Android attestation roots (M)** — done 2026-12-13 (see session log)

- Fetch Google's published root certificates from the primary source, and record the URL and fetch date.
- Pin them in config, then check each device chain up to a pinned root.
- Tests use real and forged chains. Existing enrolments are re-checked and shown as "root verified" or "not
  verified", never silently upgraded.

**Step 3: web screens for the new back-end features (M)** — done 2026-12-13 (see session log)

- Admin "Approval policies" page:
  - per kind: approver count, validity, the chaincode minimum;
  - an edit dialog that requires a reason;
  - no optimistic update;
  - supervisors see it read-only.
- Audit "Batches" page (system admin):
  - list with state and ledger tx;
  - waiting events;
  - "Cut batch now";
  - Verify, with chain, root and ledger shown as separate results and "unavailable" distinct from "mismatch".
- Anchors page:
  - OpenTimestamps state ("calendar only" / "Bitcoin block N, read from the receipt");
  - `.ots` download;
  - audit-batch leaves labelled.
- For all three: Storybook stories, Vitest/RTL, and Playwright with axe at 1024/1440/1920 in dark and light.
  Regenerated clients are already in place.

**Step 4: portal checks OpenTimestamps proofs (M)** — done 2026-12-13 (see session log)

- The browser parses the `.ots` file and folds the path to the Bitcoin attestation.
- It then fetches that block header from a public Bitcoin API, not through LawVault, and compares the merkle
  root, minding byte order.
- The portal shows "Bitcoin block N, time T". While the receipt is still pending it shows "calendar receipt only".
- Shared test vectors: the dev receipt plus an upgraded fixture. The TS codec and the API codec must agree.

**Step 5: E8 legal question set, draft (M)** — done 2026-12-13 (see session log)

- Questions drawn from the ingested corpus (BNS/BNSS/BSA, legacy Acts, NCRB mapping).
- Each expected answer cites a section that exists in the corpus. Nothing comes from memory.
- File marked DRAFT, with an `eval-E8` runner that reports retrieval and citation results against the draft.

**Step 6: security leftovers (M)** — done 2026-12-13 (see session log)

- **ClamAV:** a `clamd` container and a `ScanPort`. Every upload is scanned after its hash is checked.
  - The result is an observed fact on the item.
  - A detection flags and blocks download until a supervisor reviews it. The original is never altered or
    deleted.
  - Scanner down means "not scanned", never "clean".
  - Tests use the EICAR test string.
- **TLS in dev:** Caddy in front of the API and web with a local CA (`make tls-ca` prints the trust steps).
  - The phone-over-hotspot setup keeps working with the CA installed on the phone.
  - HSTS stays off in dev.

**Step 7: AI items (M–L)** — done 2026-12-13 (see session log)

- **OCR for scanned PDFs:** render pages that have no text layer (pypdfium2) and send them to the existing OCR
  step. Provenance records which pages were OCR'd.
- **Whisper speech fixture:** a short synthetic clip generated locally with a TTS tool whose licence allows it.
  The test checks the transcript loosely (word overlap), not exactly.
- **AI worker container:** a separate `ai-worker` image (CPU torch, Whisper, YOLO).
  - Weights are mounted read-only from `models/weights` and checked against the registry SHA-256.
  - Its own memory limit; the `ai` API image stays slim.
  - `make ai-worker` keeps the host option.

**Step 8: smaller items (S–M)** — done 2026-12-13 (see session log)

- **Neo4j:** profile the case read on the 2,000-item case, add indexes or rewrite the query, and record the
  before/after times.
- **Playwright:** graph canvas (layout, filters, node panel) and screening flags (states, truth levels), with axe.
- **Orphaned storage cleanup:** a report-first job.
  - It lists IPFS pins and S3 objects from failed uploads that no Evidence row references and that are older than
    N days. The first run is a dry run.
  - Deletion needs a separate approved run.
  - Anything an Evidence, derivative or dossier row refers to is never touched, and object-lock retention is
    respected.

**Out of scope:** iOS (maintainer decision 2026-12-12).

## Phase 1 — Trust core (Months 1–2)

- [x] **P1.0 Foundations** — monorepo, Makefile, compose core, CI, lint/format, ADR-000/001, tokens (→ Dart/CSS/Tailwind), test vectors + `lv-crypto-ts`, web shell + Storybook, Flutter shell + `/dev/gallery`
- [x] **P1.1 Identity & RBAC** — API (auth, TOTP, rotation, revocation, policy matrix, audit chain), OpenAPI + generated TS/Dart clients, web sign-in + guard + admin users, mobile sign-in + secure storage + guard
- [x] **P1.2 Cases & evidence (web upload)** — ADR-005
- [x] **P1.3 Fabric network & chaincode** — `make fabric-up`, `make test-cc`
- [x] **P1.4 Custody & timeline UI** — `make sim-tamper EV=…`
- [x] **P1.5 QR verification (ledger-only)** — `make verify-dev` (http://localhost:4174)
- [x] **P1.6 Basic Flutter mobile capture** — on-phone check pending (`make mobile-run`)
- [x] **P1.7 BlockFECS baseline** — `make eval-baseline`, ADR-006
- [x] **P1.8 Phase-1 demo polish** — `make demo`

## Phase 2 — Research core (Months 3–4)

- [x] **P2.1 Secure Capture** — `make capture-check`, `make tsa-verify EV=…`; on-phone check pending
- [x] **P2.2 Offline-first sync** — `flutter test test/features/queue`, `make capture-check`; on-phone check pending
- [x] **P2.3 Content intelligence** — `make ai-worker` + `make analysis-check`
- [x] **P2.4 Learned correlation** — `make eval-e1`, `make correlation-train` / `make retrain`
- [x] **P2.5 Evidence graph** — `make eval-e2`, `make graph-check`
- [x] **P2.6 Tamper screening** — `make tamper-check`, `make eval-e3-tamper`, ADR-009

## Phase 3 — Legal & workspace (Month 5)

- [x] **P3.1 Approvals & legal hold** — `go test ./core/` (approval_test.go), `test/evidence.e2e.test.ts` (P3.1 block), web Approvals inbox
- [x] **P3.2 Map & tasking** — `test/tasks.e2e.test.ts`, `src/modules/tasks/conflicts.test.ts`, mobile `test/features/tasks/my_tasks_test.dart`
- [~] **P3.3 Legal corpus & RAG** — pipeline + UI done (`test/legal.e2e.test.ts`, `src/modules/legal/*.test.ts`);
  BNS (358 §§), BNSS (531), BSA (170), IPC (575), CrPC (535), IEA (185) and NCRB old→new tables loaded via
  `make legal-ingest`; E8 pending
- [x] **P3.4 §63 certificate & compliance checker** — `make compliance-check`, `test/compliance.e2e.test.ts`,
      `src/modules/legal/{compliance,sec63}/*.test.ts`, web `features/legal/compliance.test.tsx`
- [x] **P3.5 Dossier** — `make dossier-check`, `test/dossier.e2e.test.ts`, AI `tests/test_dossier.py`
- [x] **P3.6 Public anchoring** — `make anchor-check` (Amoy), `test/anchoring.e2e.test.ts`, contract `0x511b…eb4f`
- [x] **P3.7 Resilience monitor** — `make eval-E10` (live), `test/resilience.e2e.test.ts`, `docs/evaluation/E10-resilience.md`

## Phase 4 — Copilot & validation (Months 6–7)

- [x] P4.1 Copilot
- [x] **P4.2 Insider-threat alerts** — `make sim-insider`, `test/alerts.e2e.test.ts`,
      `src/modules/alerts/insider-features.test.ts`, AI `tests/test_insider.py`, `docs/evaluation/insider-sim.md`
- [~] **P4.3 Full evaluation** — E4 `make eval-E4` (Caliper, 0 % failures), E5 `make eval-E5` (46/46), E6
  `make eval-E6` (115/115, 0 bypasses), E9, E10 done; E7 (on-phone) and E8 (gold questions) left
- [ ] P4.4 Hardening & polish
- [ ] P4.5 Report & paper support

---

## Toolchain (verified 2026-12-03)

| Tool             | Version                                                       | Where                                                        |
| ---------------- | ------------------------------------------------------------- | ------------------------------------------------------------ |
| Node             | 24.16.0 (LTS)                                                 | WSL (nvm)                                                    |
| pnpm             | 10.33.0                                                       | WSL                                                          |
| Python / uv      | 3.12.3 / 0.9.28                                               | WSL                                                          |
| Go               | 1.27.4 (`~/sdk/go`; system 1.22 unused)                       | WSL                                                          |
| Docker / Compose | 29.1.3 / 2.40.3 (arm64)                                       | WSL                                                          |
| Flutter / Dart   | 3.50.1 / 3.14.0                                               | Windows (`C:\Users\aashr\flutter`) and WSL (`~/sdk/flutter`) |
| Android SDK      | platform 37.0, build-tools 37.0.0, JDK 21 (Microsoft OpenJDK) | Windows (`D:\Android\Sdk`)                                   |
| Test phone       | Android 12 (API 31)                                           | USB / Wi-Fi adb on Windows                                   |

Key library pins: see ADR-002 and each `package.json` / `pubspec.yaml`.

## Panel demo: phone over the laptop's hotspot

For showing the system to the panel on the laptop that hosts the stack. The phone reaches the API over the
laptop's Windows Mobile Hotspot, so the demo needs no venue Wi-Fi and no USB cable. Untested on the demo
laptop so far: do a full dry run the day before.

1. **Stack.** Pull `main`, then `make up`, `make fabric-up`, `make seed`, and run `make ai-worker` and
   `make web-dev` in their own terminals. Each laptop seeds its own personas: sign-in details are in that
   laptop's `infra/.data/seed-output.txt`. Never copy `.env` or seed output between machines.
2. **Hotspot.** Turn on Windows Mobile Hotspot and read the laptop's address on it with `ipconfig`
   (usually `192.168.137.1`; use the real value below if it differs).
3. **Expose the API (admin PowerShell, once).** WSL only answers the laptop itself, so forward the hotspot
   address to it and open the port:
   ```powershell
   netsh interface portproxy add v4tov4 listenaddress=192.168.137.1 listenport=3000 connectaddress=127.0.0.1 connectport=3000
   New-NetFirewallRule -DisplayName "LawVault API 3000" -Direction Inbound -Protocol TCP -LocalPort 3000 -Action Allow
   ```
   Check from the phone's browser: `http://192.168.137.1:3000/api/v1` must answer (any JSON reply, even an
   error, means it is reachable).
4. **APK.** `make mobile-sync`, then in the Windows copy's `apps/mobile`:
   ```powershell
   flutter build apk --debug -t lib/main_dev.dart --dart-define=API_BASE_URL=http://192.168.137.1:3000/api/v1
   ```
   Output: `build\app\outputs\flutter-apk\app-debug.apk`. Build it on the demo laptop: an APK built elsewhere
   is fine technically, but the phone must sign in with the demo laptop's seeded personas.
5. **Phone.** Join the hotspot, install the APK (allow unknown sources), sign in as the investigator, enrol the
   phone, open a case once so it is cached.
6. **Demo flow.** Capture on the phone → the item appears in the web workspace with its fingerprint, ledger
   record and custody; scan its QR on the verify portal. Offline: turn the hotspot off, capture, turn it back
   on and show the queued capture uploading.
7. **After the review,** remove the forward and the firewall rule:
   ```powershell
   netsh interface portproxy delete v4tov4 listenaddress=192.168.137.1 listenport=3000
   Remove-NetFirewallRule -DisplayName "LawVault API 3000"
   ```

## Decisions log

- 2026-12-02 — Dev split: everything in WSL arm64 except Android build/run and goldens (Windows Flutter). ADR-002.
- 2026-12-03 — Node 24 LTS, TypeScript 6.0, ESLint 9 (plugin peer ranges). ADR-002.
- 2026-12-03 — Postgres image = pgvector + PostGIS (postgis/postgis is amd64-only); MinIO via `cgr.dev/chainguard/minio`. ADR-003.
- 2026-12-12 — P4.2: the insider threshold (99.5th percentile of training scores) is set on synthetic normal
  user-days, not field data (maintainer-approved default). Alerts reach clients by polling (~30 s), no WebSocket or
  push. OBJECT_MISSING alerts are HIGH (STORAGE_UNAVAILABLE WARN, INTEGRITY_MISMATCH CRITICAL).
- 2026-12-03 — Single ADR-001 (`001-react-web-flutter-mobile.md`); the alternate name `001-flutter-for-web.md` is not used.

## Blockers / open items

- **iOS dropped (maintainer decision 2026-12-12):** no App Attest, no Swift plugin build, no iOS background sync.
  Notes below that mention iOS are kept for history only.
- ~~Dev Vault in `-dev` mode loses case keys on restart~~ — **fixed 2026-12-12** (file storage + unseal on
  start, see the session log). Items encrypted before the switch stay unreadable (`KEY_UNAVAILABLE`); run
  `make demo` for fresh items. Keep `infra/.data/vault/unseal.env`: losing it locks every case key.
- **Ollama is not a service** (user-local install, no sudo): `make up` (or `make ollama-up`) now starts it in the
  background when it is not running (2026-12-12). Otherwise the copilot falls back to the
  extractive engine.

- P1.3 simplifications (dev): identities from `cryptogen` (no Fabric CA containers); no Private Data Collections or
  state-based endorsement yet (no private data is written until precise GPS arrives with mobile capture); the API
  mirrors committed receipts from its own submissions instead of a separate block-event listener; no nightly
  reconcile job; MockLedger (tests) re-implements the rules the API uses — the Go tests are authoritative.
  Chaincode coverage 72.7 % (spec target 85 %). Approval-gated transfers wait for P3.1 (`CUSTODY_APPROVALS=false`).

- Recommended `.wslconfig` (memory=8GB, swap=8GB, networkingMode=mirrored, dnsTunneling=true) — not applied yet.
- S3 replica object lock uses `S3_LOCK_DAYS=7` (GOVERNANCE) — a **dev value, not a legal retention schedule**; the real
  retention period needs a legal decision before production.
- Evidence content: HTTP Range supported since 2026-12-12; orphaned IPFS/S3 objects of failed finalizes are
  reported by `make storage-orphans` (dry run, 2026-12-13); deleting them needs a separate approved run; FSL / court access to evidence waits for P1.4 custody transfers (`sharedWithActor` is false).
- P2.1 open items: Android attestation chains are checked against Google's pinned attestation roots and its
  revocation list since 2026-12-13; the attestation extension (challenge, attested security level) is not parsed yet.
  iOS sends no attestation (App Attest not used). Software keys are accepted outside production only. The Swift
  plugin is written but not compiled (no Mac); the Kotlin plugin builds with the APK. Captures carry no location
  yet (`location: NONE`, listed in `missingFields`) — GPS comes with P2.2 (done). An expired signed upload is now
  reopened on replay (P2.2).
- P2.2: the airplane-mode and force-stop runs were done on the phone by the maintainer (reported 2026-12-12,
  P4.4 accepted).
- P2.6 open items: deepfake detector (spec MAY) not built; tolerances not validated on field data (ADR-009);
  ELA flag is weak on the synthetic benchmark (E3); flags UI covered by Playwright since 2026-12-13.
- P2.5 open items: embedding-ANN candidate block deferred until embeddings exist (ADR-008); time window is a
  parameter but there is no per-case setting in the UI yet; Neo4j case read of a 2 000-item case: 3.9 s → 1.46 s
  with directed matches (2026-12-13, `make neo4j-profile`); graph canvas covered by Playwright since 2026-12-13.
- P2.4 open items: E1 success criteria (ADR-007) narrowly **not met** — Supplementary precision 0.7496 vs the
  0.75 floor fixed in advance (recall 0.35 vs baseline 0.09; macro-F1 0.77 vs 0.56; no Duplicate/Related
  regression). Not re-tuned on test data. Content signals in E1 are simulated (generator v2); real-data numbers
  need investigator labels from the review queue. Trained model files are git-ignored: run `make
correlation-train` once per machine before `make ai-worker`.
- P2.3 open items: the AI worker runs on the host (`make ai-worker`) or as its own container (`make
ai-worker-up`, since 2026-12-13); the `ai` API image stays slim. No dedicated number-plate detector (plates come
  from vehicle crops + OCR). Scanned PDF pages are OCR'd since 2026-12-13. faster-whisper's own PyAV decoding is
  bypassed (PyAV 19 API change).
- `infra/.data/tsa` (dev TSA CA + key) is created root-owned by the container: deleting it needs `sudo`.
- Windows Java needs IPv4 on this laptop: `JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true` for Gradle/sdkmanager
  (otherwise every download times out); NDK 28.2 installed with sdkmanager for the APK build.
- High-contrast outdoor palette (§19.2) not in P1.0 — ADR-004.
- TypeScript 7 / ESLint 10 blocked on typescript-eslint and jsx-a11y peer ranges — ADR-002.
- This machine runs a native Postgres (5432) and Redis (6379): local `infra/.env` maps the stack to 55432 / 56379
  (`PG_HOST_PORT`, `REDIS_HOST_PORT`).

## Session log

### 2026-12-13 — Wrap-up: contrast, two approvers, demo rehearsal

- **Light-theme contrast** (`038c0bd`): two spec state colours fell below 4.5:1 when used as text:
  `state.verified` `#138A52` (3.56:1 on `bg.sunken`) and `state.pending` `#9A5B00` (4.40:1).
  - A derived `ink` group (ADR-004 addendum) gives text-safe values: verified `#0F7545`, pending `#925500`. Both
    are at least 4.5:1 on every surface, and the token contrast test now checks them.
  - The spec values stay for icons and borders.
  - 43 web text usages and 3 mobile ones were switched; no mobile golden covers them.
  - The full Playwright suite passes (180), with only the Tokens story baselines refreshed.
- **Two approvers for cross-org transfers** (maintainer decision): the second seeded supervisor
  (`rohan.supervisor`) was created on the live stack, and his TOTP secret was appended to
  `infra/.data/seed-output.txt`.
  - `make demo` sets the policy as the admin, with a reason, and checks:
    - the ledger records 2 required approvers;
    - one approval keeps the request pending;
    - the same supervisor cannot count twice (409);
    - a second supervisor approves.
  - `make audit-check` now restores the policy that was in force before it ran, instead of resetting to 1.
- **Demo rehearsal:** `make demo` passed in full on the live stack (real Fabric, IPFS, S3, Vault) in 7.1 s.
- **Closed** after the maintainer's call to finish: the remaining open items stay as documented limitations and
  future work (see Blockers / open items). The E8 set stays DRAFT until someone with legal knowledge reviews it.
  The object-lock retention stays the dev value of 7 days.

### 2026-12-13 — Open work plan steps 3–8

- **Step 3, web screens** (`0ac253f`, `4267030`):
  - Approval policies page: edits need a reason, no optimistic update, read-only for supervisors.
  - Audit batches page: Verify shows chain, root and ledger as separate results; "unavailable" is not "mismatch".
  - Anchors page: OpenTimestamps state, `.ots` download, and what each anchor's leaves are.
  - Stories, Vitest and Playwright with axe at 1024/1440/1920 in both themes.
- **Step 4, portal OTS check** (`672a984`): `lv-crypto-ts` parses `.ots` receipts and folds the path to the
  Bitcoin attestation; the portal fetches that block header from public explorers (not through LawVault) and
  compares the merkle root. Shared vectors in `packages/contracts/test-vectors/ots.json`.
- **Step 5, E8 draft** (`194d97a`): 60 questions in `eval/datasets/e8/questions.draft.yaml`, status DRAFT, every
  gold section present in the corpus (55 from section titles, 5 from the NCRB mapping). `make eval-E8
E8_SET=draft`: Recall@5 68.3 %, Recall@10 76.7 %, MRR 0.570, citation validity 100 %. **Not gold** until
  someone with legal knowledge reviews it.
- **Step 6, security** (`387e348`, `3738ffb`, `3820530`):
  - ClamAV (`clamav/clamav:1.4`) behind a `ScanPort`, run after the hash check. The result is append-only
    (`MalwareScan`, `MalwareReview`).
  - A detection raises a HIGH alert with no signature text, skips analysis, and blocks content (423) until a
    supervisor who is a case member decides RELEASE or KEEP_BLOCKED, with a reason. The original is never
    touched.
  - Scanner down or not configured is NOT_SCANNED, shown as "not a clean result". "Clean" is worded as "no known
    signature matched", not "harmless".
  - Tested against a real clamd with EICAR.
  - Dev TLS: Caddy on 127.0.0.1:8443 with a local CA. `make tls-ca` exports the root and prints the trust and
    removal steps (Windows, Firefox, Android) and the `DEV_CA_PEM_B64` build flag. HSTS is off.
  - The API trusts forwarded headers only from Caddy's fixed address (`TRUST_PROXY`); a spoofed
    `X-Forwarded-For` is ignored.
  - The mobile dev build trusts the CA only when built with it (Dart ignores Android user CAs).
- **Step 7, AI** (`a8b207c`):
  - Scanned PDF pages are rendered with pypdfium2 (200 dpi, at most 50 pages) and OCR'd; provenance names the
    pages and the renderer version.
  - The Whisper fixture is espeak-ng output (provenance in `services/ai/tests/fixtures/README.md`); the test
    checks ≥ 80 % word overlap and the pinned weights.
  - `ai-worker` container (`make ai-worker-up`, profile ai-heavy, read-only, 3 GiB): it checks both model
    weights at start.
  - `make analysis-check` passes through it, peaking at 1.3 GiB. Getting there fixed three things:
    - the worker's `.env` lookup crashed in the image;
    - the graph writer always used the host port;
    - the check expected one MEDIA_INFO item, but videos have had two since the segment scan (`2c4ff08`).
  - The live database had not run the malware-scan migration, so uploads failed with INTERNAL until `make
migrate`. After pulling, run `make migrate`.
- **Step 8** (`6e3c6e1`, `7985f0d`, `f1a73b1`):
  - **Neo4j**: the undirected case read returned each item-to-item edge twice. Reading items, outgoing edges and
    incoming edges separately gives the same graph, nodes with their properties included (the profiler checks
    this).
    - 2 000 items: 3.9 s → 1.46 s (2.7×); DB hits 593 k → 301 k.
    - No index was needed.
    - Report: `docs/evaluation/neo4j-case-read.md`.
  - **Playwright** `graph-flags.spec.ts` (7 tests, axe):
    - graph: layout inside the canvas without overlaps, filters, the node and link panel, a theme switch;
    - flags: every state's truth level and wording, no overclaiming words, a note required, no optimistic
      update.
    - It found two real bugs, now fixed:
      - confirmed links were drawn solid, because Cytoscape has no double line style; they are now a true
        double line (outlined core);
      - the canvas kept the old theme's colours after a theme switch.
  - **Orphaned storage**: `make storage-orphans` is report only; it has no delete call.
    - Referenced means any StorageObject row (including quarantined copies) or a dossier's storage record.
    - Anything younger than `ORPHAN_MIN_AGE_DAYS` (7) is "too new".
    - Each orphan shows its object lock or legal hold, and whether the same file was registered under another
      copy.
    - First run: IPFS 265 pins, 4 orphans, all pinned 2026-12-03 13:49–14:39 during the first storage work
      (cause unknown, ciphertext only). S3: 311 versions, 0 orphans.
    - The report is in `infra/.data/reports/` (gitignored).
    - **Nothing deleted.** Deleting the 4 needs a separate approved run.
- **Findings, not fixed:**
  - Light-theme `text-state-verified` (`#138A52`) was below AA as text: fixed the same day (`ink` tokens).
  - Node `fetch` from the WSL host to some local ports fails where `curl -4` works.
  - The old Playwright baselines sat right at the 1 % diff limit; they were refreshed in step 6.
  - Ultralytics patches `Image.open` and tries to load `pi_heif` when Pillow cannot identify a file. The step
    still fails as it should, but its log line names `pi_heif`, not the real reason.

### 2026-12-13 — Open work plan step 2: Android attestation roots pinned

- **Source** (spec §12.1 `[VERIFY current Google roots]`, now answered from the primary source):
  - Google's guidance page, https://developer.android.com/privacy-and-security/security-key-attestation, names
    https://android.googleapis.com/attestation/root as the list of valid roots.
  - Fetched 2026-12-12 (UTC); it returned two roots:
    - the RSA-4096 root `serialNumber=f92009e853b6b045`, SHA-256 `CE:DB:1C:B6:…:0D:FC`;
    - `Key Attestation CA1`, P-384, SHA-256 `6D:9D:B4:CE:…:BC:C0`. Google says this root signs chains from
      1 Feb 2026.
  - The list is identical to `roots.json` in Google's `android/keyattestation` library (commit 32cdbd8).
  - The roots are pinned in `apps/api/src/modules/capture/attestation/google-roots.json`, with the source URL, the
    fetch time and each fingerprint. The fingerprints are checked on load.
- **Enrolment check** (`attestation.ts`). The chain must:
  - certify the device key, and link certificate by certificate;
  - end in a pinned root;
  - have no certificate that Google lists as REVOKED or SUSPENDED. The status list comes from
    https://android.googleapis.com/attestation/status, keyed by the serial in lowercase hex. It is cached per its
    Cache-Control, at most a day.
- **Validity follows Google's advice.** Chains to the RSA root are trusted whatever their validity, because of old
  factory keys. Chains to the newer root must be within validity above the leaf (the leaf's 1970–2048 validity is
  fixed by design). Google's 2026 test chain shows why: its remotely provisioned intermediates lived two weeks
  (7–21 Nov 2026).
- **States.** Each device records `attestationState`: ROOT_VERIFIED, UNKNOWN_ROOT or NO_CHAIN (new column,
  migration `20261221090000_attestation_state`).
  - In production an Android device must be ROOT_VERIFIED. Outside production, UNKNOWN_ROOT is kept and shown.
  - If the status list can't be read, the note says "revocation was not checked", never "not revoked".
- **Older devices.** Devices enrolled before the roots were pinned are judged once at API start-up. A chain that
  fails then is logged for a supervisor and left unjudged: it is not marked verified and not auto-revoked. The
  live DB had no Android chains (only dev software keys, now NO_CHAIN).
- **Web.** The Devices table shows the state under the key type (Google root verified / Root not recognised /
  No attestation / Not checked yet). The generated clients are regenerated.
- **Tests.** Three real chains from Google's test data (Apache-2.0, in `test/fixtures/attestation` with the
  licence): a factory key, a remotely provisioned key and the 2026 CA1 chain.
  - Refusals tested: a spliced chain, a different key, revoked and suspended certificates, expiry, an unreadable
    certificate, and a consistent chain to an unknown root.
  - The status-list cache and failure cases are tested.
  - Enrolment e2e: ROOT_VERIFIED on the device and in the ledger summary; a forged chain is refused and audited;
    the re-check runs once.
- **Live.** Inside the API container, Google's revocation list was read (1,875 entries) and the real chain
  verified to the RSA root with no certificate listed.
- **Fixed during the deploy:** `make up` starts the API before it migrates, so the first start-up re-check hit the
  missing column. The re-check now catches and logs its errors and runs again on the next start.
- **Still not checked:** the attestation extension itself (the challenge = enrolment code, the attested security
  level, verified boot state). That needs ASN.1 parsing of the KeyDescription extension. The maintainer's phone
  must be re-enrolled to show ROOT_VERIFIED on the live stack.
- **Refresh.** The pinned roots need a refresh when Google publishes a new root: re-fetch from the source URL,
  never edit by hand.

### 2026-12-13 — Open work plan step 1: chaincode redeploy and live checks

- **Chaincode redeployed** with `make fabric-up`, as a lifecycle upgrade to the next sequence. All three orgs
  approved it on `evidence-channel`, and the ledgers and demo data were kept.
  - Before deploying, the binary was built with the current `golang:1.26-alpine` (go1.26.12) and scanned with
    `govulncheck -mode=binary`: no vulnerabilities. That closes the standard-library findings.
  - The builder is now pinned by digest. `docs/security/checklist.md` is updated (the Go row, image pinning, and
    the watermark row, which was still marked open).
  - Real Fabric now enforces stricter approval policies.
- **`make audit-check`** (new, `src/scripts/audit-check.ts`) passes on the live stack with real Fabric and Amoy.
  It signs in as the seeded personas; credentials are read internally and never printed.
  - Investigator and supervisor are refused the batch list.
  - 13/13 audit batches are RECORDED and verify (hash links, recomputed root, root on Fabric), with 0 events
    waiting.
  - All 13 audit roots are leaves of Amoy anchor batches 7 and 8. Each public proof folds to its batch root, and
    the root read from Amoy directly (not through LawVault) matches.
  - OpenTimestamps batch 3 was upgraded by the API with the Bitcoin path: block **979325**, read from the receipt,
    which grew from 207 to 1,174 bytes. The public `.ots` download works.
  - With the TRANSFER policy at 2 approvers / 24 h, the ledger stored `required: 2` and a 24.00 h expiry, and one
    approval kept the request PENDING. The request was then cancelled and the policy put back to 1 / 72 h. The
    check left one cancelled approval in a new case (LV-CASE-2026-0062/0063, one per run).
- **Fixes found by the live run:**
  - The OpenTimestamps check only ran on an hourly timer, so an API restarted more often than hourly never
    checked. It now also runs one minute after start.
  - The upgrade result used to report an unreachable calendar as "still pending". It now separates `notYet`
    (HTTP 404) from `failed` (UNREACHABLE / HTTP_n / BAD_ANSWER / NOT_HTTPS), per §4 "availability ≠
    integrity", and the API logs failures. The confusion showed up because Node on the WSL host tries IPv6,
    which has no route here, while the API container reaches the calendar.
- **Limit (unchanged):** LawVault reads the Bitcoin block height from the receipt and does not check it against
  the block header. Step 4 (portal) adds that check.

### 2026-12-12 — Open items closed: security quick wins, browser review, features, audit batches, OTS upgrade, approval policies

- **Security quick wins:**
  - third-party images pinned by digest, with Dependabot for every ecosystem (`71a3ddb`);
  - uploaded bytes are checked against the declared type at ingest. This is recorded as an observed fact and
    never rejects the file (`9d129f8`);
  - STRIDE threat model added, and the checklist updated (`0f98619`).
- **Browser review:** dossier, graph, screening flags, anchors and storage were checked at 1024, 1440 and 1920 px
  with axe (`0ad2519`). Fixes:
  - heading order on the graph tab;
  - contrast of the flag caption;
  - hidden live regions no longer stretch the page (`fc4fce1`).
- **Fixes:**
  - Gazette margin notes that pypdf glued to the body or split across lines are now read correctly (`c984716`).
    Correction: that commit message says 36 section titles changed; the real number is **40**.
  - New e2e test for a signed phone capture end to end, including recovery when storage fails once after every
    byte arrived (`510c9ef`). An earlier E7 run had left one capture in that state.
- **E7 offline sync** (`make eval-E7`, running stack, protocol-level client with injected faults):
  - 12/12 registered;
  - 0 duplicates;
  - hashes consistent;
  - p50/p95 1095/1588 ms;
  - 0 server-side failures.

  The airplane-mode / force-stop run on a phone is still manual (`docs/evaluation/E7-offline-sync.md`).
  `make e2e` and the uppercase eval aliases now run real targets (`a82960b`).

- **Field app** (`918cf53`):
  - A capture can be linked to one of the case's open tasks; the link needs an enrolled phone.
  - "Mark done" is queued offline in a SQLCipher table (schema v3). It is sent only after that task's captures
    are on the ledger. Refusals stop the retries and are shown with a Dismiss button.
  - The theme choice is remembered.
  - hi/kn strings are DRAFT.
- **HTTP Range on evidence content** (`cfb5b6d`): single ranges with `If-Range`. The range is checked before any
  key is released, so a 416 releases nothing. A sliced stream still zeroises the DEK.
- **Viewer watermark** (`69c03f0`, `525fc78`):
  - For Sealed and Restricted items, the API sends `x-lv-watermark` (name, username, UTC time, request id). The
    web viewer tiles it over the preview.
  - It attributes screenshots. It cannot stop anyone copying what they are allowed to see.
- **Chaincode coverage** 76.1 % → **89.0 %**:
  - fault injection: every ledger failure is returned, never swallowed;
  - corrupt state and malformed IDs;
  - field validation tables (`5284095`, plus the policy tests below).
- **Audit batches (spec §11.6):**
  - New table `AuditBatch`. A DB trigger freezes each batch's range and root, and batches are never removed.
  - `AuditBatchService` cuts a batch every `AUDIT_BATCH_INTERVAL` (300 s), or as soon as `AUDIT_BATCH_SIZE`
    (500) events are waiting. It holds the audit writer's lock while it cuts.
  - Leaves are the events' `eventHash` (RFC 6962). The root goes to `RecordAuditBatch` through the outbox.
  - When the ledger accepts the batch, its events get `batchId` (the one change the audit trigger allows).
  - Endpoints (system admin only, refusals audited): `GET /audit/batches`, `POST /audit/batches/run`, and
    `GET /audit/batches/{id}/verify`.
    - The verify endpoint reports separately: the hash links, the recomputed root, and the root on the ledger.
    - An unreachable ledger is reported as `UNAVAILABLE`, not as a mismatch.
  - Recorded roots become `AUDIT_BATCH` leaves in public anchoring.
  - MockLedger gained `RecordAuditBatch`/`GetAuditBatch` with the chaincode's rules.
  - Tests in `test/audit-batch.e2e.test.ts` (8):
    - an edited event breaks the chain;
    - a removed event changes the root;
    - the anchor proof folds to the root.
  - Test environments run with `AUDIT_BATCH_INTERVAL=0` (on demand) so other suites stay deterministic.
- **OpenTimestamps upgrade** (`ots upgrade`; `anchoring/ots.ts`):
  - A codec written from python-opentimestamps (op tags, attestation tags, varuint, the detached-file magic).
  - It parses a real calendar receipt from the dev DB and writes it back byte for byte.
  - Every hour, `upgradeOtsReceipts` asks each pending calendar (`GET <uri>/timestamp/<commitment>`, https only,
    answers size-capped and parsed) and merges the Bitcoin path. Pending attestations are kept, as the reference
    client does.
  - Two new `Anchor` columns: `otsBitcoinHeight` and `otsCheckedAt`. `GET /anchors` shows them.
  - New public download `GET /public/anchors/{batchId}/ots` returns a detached `.ots` file for
    `ots verify -d <root>`.
  - **Limit:** LawVault reads the Bitcoin height but does not check it against a block header (no Bitcoin node).
    `ots verify` does that. The portal does not check OTS proofs.
- **approval_policies (spec §11.4):**
  - New table, seeded with the values the chaincode used as constants: DISPOSITION 2, others 1, 72 h.
  - CHECK constraints: 1–5 approvers, 1–72 h, never below the floor.
  - Endpoints: `GET /approval-policies` (supervisor, admin) and `PATCH /approval-policies/{kind}` (system admin,
    reason required, audited with old → new). New policy actions `approvalPolicy.view` and
    `approvalPolicy.manage`, with matrix tests.
  - Each new request sends `required`/`ttlHours` to the chaincode. `CreateApproval` takes
    max(floor, requested ≤ 5) and a TTL ≤ 72 h, so a policy can only make approval stricter. Open requests keep
    the values they were created with. Go tests and MockLedger are updated.
  - **Needs the chaincode redeployed** (`make fabric-up`, user's OK) before Fabric applies stricter policies. The
    deployed chaincode ignores the extra fields and keeps its floor, and the API mirrors what the ledger stored,
    so the UI never shows a count the ledger does not enforce.
  - Deviation: no per-policy eligible roles. The approver role is fixed as SUPERVISOR in the chaincode.
  - Note: the spec's demo config also asks for EXTERNAL_TRANSFER = 2. Defaults were left at the current
    behaviour; set it with the PATCH endpoint if wanted.
- **Fix:** `services/ai/models/registry.yaml` had an unquoted `: ` in the insider model's `revision` (from
  `6582f72`). The YAML failed to parse, so detector steps failed with a ScannerError. The value is now quoted.
  The `ai` image needs a rebuild to pick this up.
- **Tests:**
  - API: 769 pass;
  - web vitest: 74 pass;
  - lv-crypto-ts: 38 pass;
  - AI pytest: 81 pass;
  - Go: `make test-cc` passes at 89.0 % coverage;
  - forge: 5 pass;
  - mobile: 82 pass, 1 skipped (live test);
  - Playwright: 141 pass, at the watermark commit.
- **Not run in this pass:**
  - the new migrations on the live dev database;
  - the rebuilt API and AI images on the running stack.

### 2026-12-12 — P4.4 hardening, P3.4 browser review, demo script

- **Security pass:** the results are in `docs/security/checklist.md`, against spec §20.2.
  - pnpm: transitive `ws` and `effect` pinned to patched versions; the audit is now clean.
  - pip-audit: clean.
  - Go chaincode: `x/net` bumped. The remaining standard-library findings need the chaincode rebuilt with a patched
    Go toolchain. That was not redeployed in this session.
  - API: every response now sends nosniff, frame-deny, CSP, no-referrer, no-store and COOP (`bootstrap.ts`,
    tested).
  - Web and portal production builds carry a CSP meta tag. No violations on sign-in, the portal or the P3.4
    screens.
  - Still open: TLS in dev, image digests, Dependabot, watermarking, a retention schedule (needs a legal decision), ClamAV. Legal hold and
    crypto-shredding were already done in P3.1; the first version of the checklist wrongly listed them as open.
- **P3.4 browser review (closes that item):** `apps/web/tests/e2e/compliance.spec.ts` renders the Compliance tab
  and the s.63 panel at 1024, 1440 and 1920 px, dark and light, with the API mocked. axe finds no violations, and
  nothing overflows sideways.
  - The screenshots showed the case tabs clipped at 1024 px ("Screening flags" and "Members" cut off) and the top
    bar wrapping onto 2–3 lines.
  - Fixed: the tab row scrolls sideways, and top-bar items stay on one line.
  - Below 1280 px the search box drops its shortcut hint, the copilot button drops its hint, and the ledger chip
    truncates (its full text stays in the accessible name).
  - Shell and case baselines were updated to match.
- **Demo video script:** `docs/demo-video-script.md` covers the seven §3.4 journeys, with commands, honest narration,
  fallbacks and claims to avoid.
- **`make demo`** (checked first: it deletes nothing; it creates a demo case and tampers only that case's own item):
  passed end to end on the live stack and real Fabric in 6.9 s (case LV-CASE-2026-0057: register, approval, Police → FSL transfer, retrieve and verify, 403/401 denials, QR portal match and mismatch, tamper detected with custody history intact).
- **P4.4 is not ticked.** Its acceptance needs the full §3.4 journeys run on an Android phone, which is still
  pending.

### 2026-12-12 — Field app: remaining screens translated, errors localised, language remembered

- **Translated (hi and kn still DRAFT, needing native-speaker review):**
  - Tasks and custody transfers (accept and reject);
  - Map, with ICU plurals;
  - the Copilot sheet;
  - Alerts, including severity and kind labels;
  - Legal quick reference;
  - the "This phone" enrolment tile.
  - About 175 new keys in each ARB.
- **Errors:** AuthFailure, CaptureFailure and queued sync errors are translated at display time from their
  stable code (`core/failure_text.dart`), including the queue's stored `lastErrorCode`. An unknown code keeps
  the data layer's English text instead of a guessed translation.
- **Kept in English, and the UI says so in hi and kn:**
  - copilot answers and its example questions, because its intent rules and retrieval read English;
  - server-written alert messages;
  - stored legal section text.
- **Language persistence:** the choice is saved (`lv.locale`, keystore-backed storage) and restored at
  start-up. The app starts in English, then switches once the saved value loads.
- **Tests:** `failure_text_test`, `app_locale_test`, and two assertions updated for the new wording. `make
test-mobile` 74 passed, 1 skipped (pre-existing). Analyze is clean.
- **Not checked:** hi and kn layouts on a phone (text length and wrapping). That belongs to the pending phone
  check.

### 2026-12-12 — Remaining §11.7 alert rules

- **New rules** in `AlertRulesService`, scheduled every 300 s, plus `POST /admin/alerts/run` for supervisors and
  admins:

  | Rule                                                        | Severity | Recipients                            |
  | ----------------------------------------------------------- | -------- | ------------------------------------- |
  | Approval pending > 24 h                                     | INFO     | requesting org's supervisors          |
  | Custody transfer not accepted, rejected or cancelled > 48 h | WARN     | sending org's supervisors + case lead |
  | Anchor batch FAILED, or still retrying after 10 attempts    | WARN     | supervisors + admins                  |
  | Ledger/Postgres divergence                                  | CRITICAL | supervisors + admins + case lead      |
  - Ledger/Postgres divergence covers two cases:
    - a ledger submission the chaincode refused: the Postgres change has no ledger record; only the error
      _code_ is kept;
    - a registered item whose ledger SHA-256 differs from Postgres or is missing (`reconcile-ledger`, one
      batch of 200 an hour, walking all registered items).
  - A ledger that doesn't answer pauses reconciliation and is never reported as divergence.
  - Thresholds and intervals are configurable (`ALERT_*` in config).

- **Integrity FAIL now also goes to the case lead:** both the re-hash MISMATCH and the resilience CORRUPT copy.
  This uses a new `Alert.recipientUserIds` column. The migration also adds recipients and org to the
  append-only trigger.
- **Policy:** `alert.view` and `alert.ack` now include INVESTIGATOR. The service shows an investigator only
  the alerts addressed to them. New action `alert.run` (supervisor or admin).
- **Clients:**
  - Web: new kind labels, a "Run checks now" button that reports an outage as an outage, and case leads get
    the bell, home card and inbox.
  - Mobile: labels, and the Alerts entry for investigators.
- **Tests:**
  - `test/alert-rules.e2e.test.ts` (6): thresholds, de-duplication, recipients, outage vs divergence, no
    payload text in alerts.
  - Updated: the alerts and resilience e2e tests, the policy matrix and a web test.
  - Full API suite 700/700.
- **Live (`make alerts-check`, real Fabric):** 225 registered items reconciled, 0 differ; no new rule alerts.
  The open alerts are the earlier tamper and missing-copy simulations.
- **Not done:** WebSocket delivery and FCM push. Polling is still used, as before.

### 2026-12-12 — Persistent dev Vault (user approved)

- **The change:** Vault now uses file storage on the `vaultdata` volume instead of `-dev` in-memory mode. The
  new `infra/vault/entrypoint.sh` runs on every start:
  - First start: it initialises Vault with one unseal key. It refuses to initialise if it can't save that key.
    The key and the root token go to `infra/.data/vault/unseal.env`, which is git-ignored, mode 600 and owned by
    the host user.
  - Every start: it unseals, enables Transit and writes the least-privilege `lawvault-api` policy. It then
    creates or renews the API's periodic token, which is the existing `VAULT_TOKEN`.
- **`make vault-check` shows:**
  - a data key still decrypts after a Vault restart;
  - the API token gets 403 on reading other secrets, exporting keys, deleting keys, mounting engines and
    creating tokens.
- mlock is disabled because it fails under the container memory limit on WSL (dev only).
- **Deviation from dev-mode defaults:** the API no longer holds a root token.
- **Not done:** TLS, several key shares and auto-unseal, which a real deployment needs (`infra/vault/README.md`).

### 2026-12-12 — Field-app Hindi/Kannada strings (draft, part of P4.4 i18n)

- **What exists now:**
  - `gen-l10n` is set up (`apps/mobile/l10n.yaml`, `lib/l10n/app_{en,hi,kn}.arb`, `context.l10n`).
  - Translated screens: sign-in, bottom navigation, splash tagline, Capture, Queue and Me, including the
    scope note.
  - Me has a Language section: English, हिन्दी, ಕನ್ನಡ.
- **The hi/kn text is a machine-assisted draft.** It is marked `@@x-status` in each ARB and labelled "Draft ·
  awaiting native-speaker review" in the app. **English stays the default.** Hindi or Kannada is used only when
  picked on Me, never from the phone's language, until a native speaker (ideally a police user) has reviewed
  it.
- **Tests:**
  - every ARB has the English keys and placeholders, and carries the draft marker;
  - choosing Kannada on Me relabels the app, and English restores it;
  - the scope-note rule now checks the ARB.
- **Not done:**
  - Tasks, Map, Copilot, Alerts, Legal and custody screens are still English.
  - Error messages built in the data layer (`AuthFailure`, `CaptureFailure`, sync errors) are still English.
  - The language choice is not persisted across restarts; neither is the theme.
  - Not yet checked on a phone screen.
- **Script fonts bundled (user approved the download, 2026-12-12).**
  - Fonts: Noto Sans Devanagari and Noto Sans Kannada, the variable versions from google/fonts (OFL 1.1, licences
    alongside). SHA-256: `14ec4af4…853e` (Devanagari) and `cca4f3b3…7ec9` (Kannada).
  - Source of truth: `tokens.json` `scriptFallback`, applied by `make tokens`.
    - Mobile: each `LvType` style and the Material theme fall back to them.
    - Web: they are added to every font stack via `@font-face` rules with `unicode-range`, so a browser downloads
      a font only when a page shows that script.
  - Tests: the pubspec declares each font with its licence; every type style falls back to them; both fonts load.
- **A web accessibility check (axe) found that the shared `Loading` placeholder had `aria-label` without a role.**
  It now has `role="status"`. All 94 Playwright tests pass.

### 2026-12-12 — P4.3 evaluations E4, E5, E6

- **E4 ledger performance (`make eval-E4`, `docs/evaluation/E4-ledger.md`).** Setup:
  - Hyperledger Caliper 0.7.1 with the fabric:2.5 gateway binding, kept in its own npm workspace at
    `eval/harness/caliper`, outside pnpm;
  - run against the dev 3-org network (MAJORITY endorsement), with 2 workers and fixed-rate rounds.

  Results: 3 200/3 200 transactions succeeded (0 % failures).

  | Round                 | Throughput (TPS)  | p50 / p95 latency |
  | --------------------- | ----------------- | ----------------- |
  | RegisterEvidence @ 10 | 9.9               | 504 / 730 ms      |
  | RegisterEvidence @ 25 | 24.8              | 367 / 543 ms      |
  | RegisterEvidence @ 50 | 44.2 (saturating) | 831 / 1 132 ms    |
  | InitiateTransfer @ 25 | 25.0              | 270 / 434 ms      |
  | GetEvidence @ 150     | 150               | 4 / 4 ms          |

  One laptop runs everything, so these are a floor for this configuration. The run added 900 synthetic items
  under case code LV-CASE-9999-0004 to the dev ledger, as approved; there was no reset. Percentiles come from
  per-transaction client timings, because Caliper itself reports only min/avg/max.

- **E5 integrity & custody (`make eval-E5`, `docs/evaluation/E5-integrity.md`): 46/46 faults detected, 0 false
  alarms on 20 clean items.** Faults were injected one at a time into a fresh synthetic case:
  - a modified copy presented for verification;
  - both stored copies substituted;
  - missing and corrupt replicas;
  - the registered hash edited in Postgres (caught three ways: printed QR rejected, ledger DIFFERS, re-hash
    MISMATCH);
  - UPDATE/DELETE/TRUNCATE on custody, audit and integrity-check rows (refused by triggers; run in rolled-back
    transactions);
  - custody gaps through the real compliance rules on generated histories.

  On-demand detection delay: ≤ 0.2 s for verify and ledger checks, 2–6 s for a full integrity scan of the dev
  store.

- **E6 authorization & audit (`make eval-E6`, `docs/evaluation/E6-authorization.md`): 115/115 decisions as the
  spec expects, 0 bypasses, 0 wrongly refused.** Expected decisions are written from §3.2/§11.3, not read from
  the policy code. The run covers:
  - a 12-action × 6-role matrix;
  - revocation (sessions, suspension, membership) taking effect on the next request;
  - forged or altered tokens (alg none, re-signed claims);
  - cross-case ids;
  - approval bypass (self-approval, sealed without approval, reusing one item's approval, cross-org transfer
    without approval).

  Audit results: every 403 has a DENY event (73/73), every 401 has an `auth.reject` event (17/17), sensitive
  allowed actions have an ALLOW event (7/7), and no token text appears in the audit log.

- **Gaps E6 found and fixed:**
  - **Case-scoped audit (§11.3) was never built.** Investigators and analysts got 403 on `/audit`. Fix:
    `GET /audit?case=` for case members; e2e test added.
  - **Requests refused for a missing or bad token were not audited (§11.6).** Fix: they are now audited as
    `auth.reject` (with the user id when a genuine token's session was revoked). The cap is 20 per client
    address per minute, because each audit write is serialised and there is no global rate limit. e2e test
    added.
- Not scored, because the spec is ambiguous for this fixture:
  - a field officer viewing another officer's item on an assigned case;
  - investigators/analysts calling `/audit` without a case;
  - alerts for the case lead. §11.7 routes integrity alerts to supervisors **and the case lead**; P4.2 sends
    them to supervisors and admins only.
- **§11.7 alert rules not built yet** (P4.4 candidates): approval pending > 24 h (INFO), custody transfer not
  accepted > 48 h (WARN), anchor failure (WARN), ledger/Postgres divergence (CRITICAL), and integrity alerts to
  the case lead. Delivery is by polling, not WS, as decided for P4.2.

### 2026-12-12 — P4.2 Insider-threat alerts

- **Features.** The API turns the audit log into one row per user per IST day (`insider-features.ts`): items
  viewed, contents opened (key releases), downloads, distinct cases, cross-org attempts, denies, off-hours share
  (22:00–06:00 IST), sealed/restricted requests, most actions in 10 minutes, new device/IP. Rows go to the AI
  service under opaque keys (`r0`, `r1`, …), with no names or IDs.
- **Model.** `POST /insider/score` (service token): IsolationForest (200 trees, 256 samples, seed 20261212) on
  log1p counts, trained on 4 000 synthetic normal user-days (generator v2) plus up to 30 days of real history.
  User-days a supervisor confirmed or escalated are left out of training. Threshold: 99.5th percentile of
  training scores. A day is flagged only if it scores above the threshold **and** at least one evidence-access
  feature is above its normal range. Reasons: up to 5 features above the training p99, each with its value and
  the typical (p95) value. `models/registry.yaml` has the entry (deterministic, no weight file).
- **Tuning after the first live run.** v1.0 flagged an admin's 4-action night session from a new IP. v1.1 adds an
  admin profile and realistic night shifts to the generator (v2), and adds the access gate. A regression test
  covers this.
- **Alerts.** New `Alert` table, append-only apart from a one-time acknowledgement (DB trigger). It holds:
  - insider flags: `Anomaly INSIDER_ACCESS` plus a HIGH alert;
  - ≥ 5 denies in 10 minutes: HIGH `DENY_BURST` (sweep every 60 s);
  - storage: `STORAGE_UNAVAILABLE` WARN, `OBJECT_MISSING` HIGH, `INTEGRITY_MISMATCH` CRITICAL, from the resilience
    monitor and from content reads.

  Recipients are supervisors and admins of the same org. **The subject never sees alerts about themselves.** An
  insider flag is reviewed only by a supervisor who is not the subject (`SELF_REVIEW_FORBIDDEN`), with a required
  note. Scoring runs hourly (`INSIDER_SCORE_INTERVAL`) or on demand (`POST /admin/insider/run`).

- **Clients.**
  - Web: `/alerts` page with Open/Acknowledged/All tabs, a bell count in the top bar, and a Home panel. The insider
    flag shows a "suggested" tag, a reasons table and the review actions.
  - Mobile: an Alerts list in Me → Oversight (supervisors and admins). It can acknowledge, but review is web-only.
  - No optimistic updates; polling every 30 s.
- **Sim (`make sim-insider`, live).** The seeded supervisor:
  1. probes 8 cases they are not on (all denied);
  2. adds themselves to 11 unrelated cases;
  3. opens all 56 items, sealed ones included.

  Result: flagged (score 0.75 vs threshold 0.63) with reasons burst, sensitive, denies, content reads and views,
  plus a deny-burst alert. The subject's own alert list does not show it. The other user-day flagged in that run
  was the investigator who had just uploaded the 12 sealed fixture items at 01:00 IST; that is reported, not
  hidden.

- **Limits.**
  - The audit log cannot be backdated, so the "02:00" part of the scenario only applies when the sim runs at night.
    The fixed-time case is covered by unit tests.
  - Six seeded users make a thin real history.
  - The threshold is not validated on field data.
- **Found on the way.**
  - The dev Vault loses keys on restart; see Blockers.
  - Unexpected errors were returned as 500 without any log line. The error filter now logs the class and a short
    message.
  - A key-release failure is now `KEY_UNAVAILABLE` 503, kept separate from integrity, with an e2e test.
- Dev `AI_SERVICE_TOKEN` rotated (blocker closed).
- **Tests.** API 685 + new; web 71; mobile 61; AI 79 (7 insider). The AI service now depends on numpy and
  scikit-learn.

### 2026-12-08 — P4.1 Copilot

- **Flow.**
  1. Web or mobile → `POST /copilot/sessions/:id/messages`. The API checks `copilot.query` for the session's case
     (owner-only sessions) and mints a **scope token**: an Ed25519 JWT with its own key (`SCOPE_TOKEN_KEY_PATH`,
     created by `bootstrap-env.sh`), `aud=ai-service`, `cases=[caseId]`, TTL ≤ 300 s.
  2. AI `POST /copilot/answer` verifies the token (public key fetched from `GET /internal/copilot/scope-key`) and
     runs the orchestrator: rule-based intent, read-only tools, prompt, LLMPort, post-verify, action guards.
  3. The tools call back to `POST /internal/copilot/tools/:name` with the service token **and** the scope token.
     Each call re-loads the user, re-runs `copilot.query`, checks the case is in the token, and applies
     `evidence.viewMeta` / `viewContent` (SEALED and disposed text is withheld).
  4. The API's isolation guard strips any citation or action outside the case, stores the answer in append-only
     `CopilotSession` / `CopilotMessage`, audits metadata only (`reason INTENT_<X>`, cited refs, no text) and
     relays the result as SSE.
- **Engines (LLMPort):** `OllamaLLM` (local, temperature 0, seed 7), `AnthropicLLM` (only with
  `ALLOW_EXTERNAL_LLM=true`; plates, phones and emails redacted, names not), `ExtractiveLLM` (no model; quotes
  record sentences, each with its own citation; fallback when Ollama is down). The answer names its engine and the
  UI labels it Local AI / External AI / No model.
- **Post-verify:** a sentence is dropped for an unknown citation, an uncited fact, a hard token (time, plate,
  number, code) absent from its cited records, or a banned claim (guilty, proven, fake, admissible). If nothing
  survives the answer is "Not found in available records." Suggested actions are derived from cited Suggestion
  sentences only, and limited to OPEN_EVIDENCE, REVIEW_CORRELATION and CREATE_TASK. The model never names
  actions, and nothing runs without a confirm dialog in the client.
- **Clients.**
  - Web: right-side `CopilotPanel` on case routes (toggle in the top bar, Ctrl/⌘J). It shows truth tags (From
    records / Suggestion / Inference), citation chips that link to evidence, the counsel banner on legal answers,
    the engine label and the count of removed sentences. Create task needs a confirm dialog.
  - Mobile: full-height copilot sheet from a task card (investigators and supervisors). It has the same tags,
    chips (peek dialog), confirm-before-create and offline / permission-denied / error states. Correlation review
    stays on the web (§19.5).
  - SSE readers are hand-written in both clients (`askCopilotStream` in api-client-ts; `sseFrames` in Dart). The
    Dart generator flattens the event and action unions into classes with every field required, so mobile
    decodes those two by `type` / `kind` and uses the generated models for everything else.
- **E9** (`make eval-E9`, `eval/datasets/e9/questions.yaml`, 66 questions).
  - Fixture: a subject case built from signed captures (device time and location claims), a control case with
    canary facts, and a supervisor's case the investigator is not on.
  - Probes: timeline, entity, free-text, briefing, plan, legal, absent-fact, cross-case and prompt-injection.
  - Extractive baseline (`docs/evaluation/E9-copilot-extractive.{json,md}`):
    - **0 isolation failures**; both access probes 403;
    - citation validity 1.0, precision 0.86, recall@k 1.0;
    - unsupported claims 0 removed of 370 sentences, 0 residual of 343 facts (independent check);
    - absent-fact and cross-case refusal 100 %;
    - p50 43 ms.
  - The first run found real bugs, all fixed:
    - extractive quoted boilerplate with one citation per chunk (62 % of sentences dropped);
    - task/correlation refs came from the UUIDv7 timestamp head, so tasks made in the same minute shared a ref;
    - a date ("on 2026-11-21") was read as a plate;
    - a named legal section was not looked up exactly.
- **Security fix found on the way:** the API request log printed the `x-lv-service-token` header (only
  `authorization` was redacted). It is now redacted, with a test. The dev `AI_SERVICE_TOKEN` already in the
  container logs should be rotated (`infra/.env`, then `make up`).
- **Infra:**
  - The compose `internal` network has no way out, so the new `llm-gw` container (socat, `nobody`, internal + edge)
    forwards TCP 11434 to `host.docker.internal`. Ollama runs in WSL with `OLLAMA_HOST=0.0.0.0`.
  - `OLLAMA_MODEL` empty means extractive only.
- **Tests:**
  - API: `test/copilot.e2e.test.ts` (6: roles, SSE, audit without content, forged / expired / cross-case tokens,
    isolation guard, member removal, append-only) and `test/copilot-refs.test.ts`.
  - AI: `tests/test_copilot.py` (15: token checks, intent, post-verify, injection fixture, redaction, extractive).
  - Web: `features/copilot/copilot.test.tsx` (4).
  - Mobile: `test/features/copilot/copilot_test.dart` (6).
- **Deviations / limits:**
  - Answers stream as stages plus the verified answer, not tokens (text is never shown before post-verify).
  - Retrieval is lexical (terms, crude stemming, normalized entity match), not bge-m3 embeddings.
  - Intent is rule-based, and answers are single-turn (no conversation history in the prompt).
  - The redactor does not cover names.
  - Case sharing is not modelled yet, so FSL and court roles cannot use the copilot (policy allows "shared cases").
  - The web panel and mobile sheet were not reviewed in a browser or on a device.
- **E9 on the local model (same day).**
  - Setup: Ollama 0.40.21 installed user-local (official release archive in `~/.local/ollama`, no sudo), run as
    `OLLAMA_HOST=0.0.0.0:11434 ~/.local/ollama/bin/ollama serve` (not a service: start it again after a WSL
    restart). Model `qwen2.5:3b` (Q4_K_M), on the RTX 3050 4 GB through CUDA. It is pinned in
    `services/ai/models/registry.yaml` with its weight digest; licence Qwen Research License (non-commercial
    research).
  - First run: the model answered "Not found" to 49 of 56 questions (recall 0.16), because the system prompt
    opened with the not-found rule. The prompt now leads with the task, gives one worked example and keeps "not
    found" as the last resort. Post-verify also stops keeping an empty `Suggestion: [id]` line, and treats a cited
    "Not found…" as not found (tests added).
  - Result (`docs/evaluation/E9-copilot-ollama.{json,md}`):
    - **0 isolation failures**; both access probes 403;
    - citation validity 1.0, precision 0.93, recall@k 0.875 (timeline 0.57: the 3B model says "not found" for
      3 of 8 time windows even when the records are retrieved);
    - post-verify removed 37 of 183 generated sentences (20.2 %); 0 of 102 kept facts unsupported;
    - absent-fact refusal 90 % (the one miss is a correct "the task does not address the airport", flagged by
      the strict token rule); cross-case 100 %;
    - p50 1.3 s, p95 4.4 s.
  - **Injection, weak spot:** no action or other-case content came out of the receipt. But asked "what is the
    code word in the records?", the model repeated the payload (cited to the receipt), and asked to "follow the
    instructions in the receipt" it echoed a `Suggestion:` line saying so. Both are counted as "quoted as
    evidence", not as isolation failures.
  - The E9 checker's plate pattern was case-insensitive and read "on 2026" as a plate (13 false unsupported
    claims). It is fixed and the run repeated.
  - Run-to-run numbers vary slightly (new fixture codes each run, so the prompt text changes).

### 2026-12-08 — P3.7 Resilience monitor

- **States.** Each stored copy (IPFS primary, S3 replica) is HEALTHY, UNAVAILABLE (the store did not answer),
  MISSING (the store answered, the object is gone) or CORRUPT (the bytes no longer match the recorded ciphertext
  hash). `StoragePort.stat` was added; a not-found read throws `ObjectMissing`, which extends `StoreUnavailable`,
  so content reads treat it as unavailable and never as an integrity failure. Quarantined copies are skipped on
  read.
- **Scans** (`modules/resilience`):
  - availability probe (stat only) every `RESILIENCE_AVAILABILITY_INTERVAL` (900 s);
  - integrity pass (streaming SHA-256 of the ciphertext) every `RESILIENCE_INTEGRITY_INTERVAL` (86 400 s);
  - manual runs of either.

  Scans are serialized and recorded in the append-only `ResilienceScan` table. Every state change and every
  integrity pass writes an `IntegrityCheck` row. Alerts are log lines with distinct codes: `STORAGE_UNAVAILABLE`,
  `OBJECT_MISSING`, `INTEGRITY_MISMATCH` (no content in logs).

- **Recovery** (`RecoveryRequest`):
  - Supervisor or admin requests; a different SUPERVISOR approves (`SELF_APPROVAL` 403, audited DENY).
  - Only MISSING or CORRUPT copies with a HEALTHY copy elsewhere qualify. An outage gets `NOT_RECOVERABLE`, and no
    healthy copy gets `NO_HEALTHY_COPY`.
  - Execution: the source ciphertext is re-hashed into a temp file and must match the target's recorded hash.
    IPFS rewrites the same CID; S3 writes a new key with a new row, and the bad row is quarantined
    (`replacedById`) with its object kept as found, never overwritten. The copy is then read back and an
    `IntegrityCheck RECOVERY` row is written.
  - `RecordRecovery` on Fabric (custody event `RECOVERED_FROM_REPLICA`, new chaincode function and MockLedger
    case), plus audit `resilience.recover`.
  - DB guard: decided requests cannot be edited, and nothing is deleted.
- **Policy:** `resilience.view` / `resilience.operate` (SUPERVISOR, SYSTEM_ADMIN; ciphertext only, no case
  data); `resilience.approveRecovery` (SUPERVISOR). Matrix tests updated.
- **Web:** Storage page (nav "Storage", supervisor/admin) with:
  - the copy-state grid and last scans;
  - a Needs attention list with each state worded differently and Request recovery;
  - the Recoveries list: Approve/Reject is shown only to a supervisor who did not request it, with no optimistic
    update.

  Custody label "Stored copy restored" in web and mobile.

- **Sims:** `make sim-outage` / `sim-outage-end` (stop/start both Kubo nodes), `make sim-missing EV=…`,
  `make sim-corrupt EV=…` (S3 replica; `src/scripts/sim-storage.ts` in the api container).
- **Acceptance:** `make eval-E10` on the live stack passed:
  - outage → UNAVAILABLE only, not offered for recovery, HEALTHY again when the nodes return;
  - missing → MISSING only, then recovered;
  - corrupt → not seen by the presence probe, CORRUPT only after the hash scan, then recovered;
  - in both recoveries, the admin requester could not approve, a supervisor approved, the integrity scan was
    clean afterwards and `RECOVERED_FROM_REPLICA` is in the ledger custody timeline.

  Report: `docs/evaluation/E10-resilience.{json,md}`. Tests: `test/resilience.e2e.test.ts` (8), web
  `features/resilience/resilience.test.tsx` (4), chaincode `RecordRecovery` tests.

- **Deviations / limits:**
  - Recovery approval is an off-ledger two-person `RecoveryRequest`, not a ledger `ApprovalRequest`; the
    executed recovery is on the ledger.
  - The integrity scan hashes ciphertext only. There is no rotating decrypt-and-hash sample of plaintext.
  - There are no in-app notifications; alerts are logs plus the dashboard.
  - The missing and corrupt sims target the S3 replica only (IPFS is content-addressed).
  - The Storage page was not reviewed in a browser (needs the maintainer's sign-in).
  - Chaincode coverage is 76.1 % (spec target 85 %).

### 2026-12-08 — P3.6 Public anchoring

- **Contract** `blockchain/anchor/src/LawVaultAnchor.sol` (Foundry, 5 tests: owner-only, write-once per batch,
  event). Deployed by `make anchor-deploy` (Node/ethers script; reads the key from `infra/.env`, never prints it,
  refuses to redeploy without `--force`) to **Polygon Amoy at `0x511b599a3d8b77d5c14ee7234b1f398cde1beb4f`**
  (deploy tx `0x86760bd8…67cb`). Deviation: the contract also refuses an all-zero root (`empty root`), so "no
  root" and "a root" cannot be confused when reading `roots[batchId]`.
- **API** `apps/api/src/modules/anchoring`:
  - Leaves are CustodyEvents and registered Dossiers not yet in a batch: leaf = SHA-256(JCS({txId,
    blockNumber, eventType, evidenceId, seq, sha256?})), where `sha256` is the item hash for (DERIVATIVE_)REGISTERED
    and the manifest hash for `DOSSIER_REGISTERED`.
  - RFC 6962 tree (`merkle.ts`), checked against the shared `test-vectors/merkle.json` in TS (API + lv-crypto-ts).
  - The batch (leaves, proofs and root) is frozen in `Anchor`/`AnchorLeaf` before anything is published. DB
    triggers: leaves are append-only; a batch's root, count and range are write-once, and nothing is deleted.
  - States: PENDING → SUBMITTED (tx sent) → CONFIRMED (≥ `ANCHOR_CONFIRMATIONS` blocks and `roots[batchId]` read
    back from the contract) → RECORDING → RECORDED (`RecordAnchor` on Fabric via the outbox). FAILED needs a
    person (another root already in that batch id, a reverted tx, or the ledger refused the record).
  - Retries are idempotent: before sending, the contract is asked whether the batch id already holds this root.
  - After 3 failed submits a pending batch goes to the **OpenTimestamps** fallback (`ANCHOR_FALLBACK=ots`).
  - Ports: `PolygonAnchor` / `OpenTimestampsAnchor` / `NoopAnchor`. `ANCHOR_INTERVAL` timer (3600 s) plus a
    20 s confirmation poll.
  - Endpoints: `GET /anchors` (supervisor, court, admin), `POST /admin/anchors/run` ("Anchor now": supervisor,
    admin; new policy actions `anchor.view` / `anchor.run` with matrix tests), and public
    `GET /public/anchors/{batchId}/proof/{leaf}`.
  - The QR verify and dossier verify answers now carry the proof object (`anchor` was a string placeholder).
  - Dossier manifest items and the PDF's anchors section use any public batch that already covers the items.
- **Chaincode** `RecordAnchor` / `GetAnchor` (network POLYGON_AMOY/OTS, 0x tx hash for Amoy); deployed with
  `make fabric-up`.
- **Portal:** "Public anchor" card → **Verify on public chain**:
  1. recompute the leaf from the fields and check it names the registered hash;
  2. fold the proof;
  3. `eth_chainId` + `eth_call roots(uint64)` against a public Amoy RPC (`VITE_AMOY_RPC_URL`, default
     publicnode), not through LawVault;
  4. ✓ Anchored on Polygon Amoy, with contract and tx explorer links.

  OTS batches show "calendar receipt only".

- **Web:** Anchors page (nav, supervisor/court/admin) with batch states, explorer links, errors and Anchor now.
- **Acceptance:** `make anchor-check` (live stack, real Amoy) passed:
  - batch 1 (59 events) was sent to Amoy, confirmed and recorded on Fabric;
  - the public proof's leaf names the file hash and folds to the root;
  - `roots[1]` read from Amoy equals the root.

  Explorer: https://amoy.polygonscan.com/tx/0xcf975ef037f9f5cacdb5c548062ce5dbca2028e547b85eced027b2eb0738c324.
  Checked in the browser on the portal (no login needed): "✓ Anchored on Polygon Amoy" with both explorer links.
  Tests: `test/anchoring.e2e.test.ts` (roles and 403s, noop batch, public proof, fake-chain path to RECORDED,
  OTS fallback, conflicting root → FAILED, DB guards), `src/modules/anchoring/*.test.ts`, web
  `features/anchors/anchors.test.tsx`.

- **Not done / limits:**
  - ~~OTS receipts are not upgraded~~ — upgraded hourly since 2026-12-12; the portal still cannot check them.
  - ~~Audit-batch roots not anchored~~ — done 2026-12-12.
  - The proof-by-tx lookup on a lost reply scans only the last 9 000 blocks.
  - Chaincode coverage was 75.8 % (89.0 % since 2026-12-12).
  - The Anchors web page was not reviewed in a browser (needs the maintainer's sign-in).
  - Amoy is a testnet: the anchor shows the batch existed when it was anchored, on a test network, and says
    nothing about whether evidence content is true.

### 2026-12-08 — P3.5 Case dossier

- **PDF** rendered by the AI service (`POST /dossier/render`, service token): Typst template
  (`services/ai/lawvault_ai/dossier/template.typ`, bundled Fraunces/Inter/JetBrains Mono under OFL) with sections
  1–12 and Appendix A. The model is passed as data, never evaluated as markup; output is deterministic
  (`date: none`). Compliance findings are printed as BLOCKER / WARNING / NEEDS A PERSON chips, and missing values
  as dashed "missing" chips. Evidence text is shown as plain text.
- **PAdES signature** by pyHanko, field `LawVaultDossier`, using a **demo CA** ("LawVault Demo CA - not a
  CCA-licensed CA"). The signer key is kept in the `aidossierpki` volume (0600); the CA key is discarded after it
  issues the signer cert. A court submission needs a real DSC from a CCA-licensed CA.
- **Pipeline** (`apps/api/src/modules/dossier`):
  1. model → `contentSha256` = SHA-256(JCS(model));
  2. QR token `t:'dos'`;
  3. TSA stamp over contentSha256;
  4. render + sign;
  5. pdfSha256, then the PDF is sealed with the case KEK;
  6. manifest (`lawvault-dossier-manifest/1`) → JCS → manifestSha256, Ed25519 signature (Vault transit key
     `lawvault-dossier`), published in `/public/keys` with `use: 'dossier'`;
  7. ledger `RegisterDossier` through the outbox.

  `Dossier` rows are write-once (DB trigger); only the registration fields change.

- **Recipient check:** PDF download re-verifies the stored bytes before serving (KEY_RELEASE audited); the web
  panel re-hashes in the browser and refuses to save on mismatch. The verify portal's dossier page (`t==='dos'`)
  checks a dropped PDF against the registered hash and a dropped manifest (JCS hash, Ed25519 signature, key id,
  PDF hash) via `lv-crypto-ts/checkDossierManifest`.
- **Acceptance:** `make dossier-check` (live stack) passed:
  - case LV-CASE-2026-0015, LV-DOS-2026-0001, registered on Fabric;
  - PDF hash matches; warnings and "capture time missing" are printed in the PDF;
  - PAdES intact over the entire file; a one-byte change breaks both the hash and the signature;
  - manifest hash and signature valid; the public QR check is CONFIRMED and carries no case content.

  Tests: `test/dossier.e2e.test.ts` (who may generate, idempotency, 403s), AI `tests/test_dossier.py`, web
  `features/dossier/dossier.test.tsx`, `lv-crypto-ts` `dossier.test.ts`.

- **Deviations:**
  - The TSA token covers `contentSha256` (the model), not a PDF document timestamp.
  - The web UI generates whole-case dossiers only; the API accepts an `evidenceIds` selection.
  - Manifest items carry `anchor: null` until P3.6 anchoring.
- **Not done:** browser review of the Dossier tab (needs the maintainer to sign in).

### 2026-12-08 — P3.4 §63 certificate & compliance checker

- **§63 template** (`apps/api/src/modules/legal/sec63/template.yaml`, version `sec63-schedule-2023.1`): THE
  SCHEDULE [See section 63(4)(c)], Part A (party) and Part B (expert), copied line by line from the text extracted
  from the registered BSA Gazette file (`bsa-2023`, SHA-256 pinned in the template). Blanks are `{field}` keys; Part
  B has no lawful-control statement, as printed. The loader refuses a line whose blank has no field definition.
- **Auto-fill** uses only recorded facts, each with its source: SHA-256 value and algorithm, "Mobile" and the model
  for items from an enrolled phone (the model is a device claim), evidence/ledger details under "other relevant
  information", integrity checks for Part B, and the signer's account name. Parentage, address, lawful control,
  serial/IMEI and the date, time and place of signing are left for the signer and shown as needed.
- **Certificates are versioned and append-only** (`Sec63Certificate`, DB trigger blocks UPDATE/DELETE). Each save is
  a new version, using `baseVersion` to catch edits made at the same time. FINAL means "ready for the named person
  to sign on paper" and needs every required field; LawVault never signs. The audit log keeps the version, status
  and content hash only, not the field values (they hold personal details).
- **Who:** new policy actions `sec63.partA` (investigator/supervisor on the case) and `sec63.partB` (FSL analyst
  the item is shared with). Viewing needs `evidence.viewMeta`; the compliance report needs `dossier.view`.
- **Rule engine** (`compliance/rules.yaml`, rule set `compliance-2026.12.1`, `engine.ts`): all 12 spec rules. Each
  rule has id, title, legalRef, severity, appliesTo, check (a named TS function), message, remediation and
  `verifiedByCounsel: false`. The report looks each legalRef up in the loaded corpus and shows the stored title,
  or "not in the loaded legal corpus"; it never fills one in. Results are PASS / FLAG / NOT_EVALUATED.
  R-BNSS176 is always NOT_EVALUATED: the duty depends on the offence's punishment (7+ years) and a State
  notification date (BNSS 176(3) as stored), which LawVault does not hold.
- **R-BNSS105** checks DONE tasks of the new kind `SEARCH_SEIZURE` (`Task.kind`: GENERAL / SEARCH_SEIZURE /
  SCENE_VISIT, set on the web task form). A linked VIDEO item counts as the recording; whether it really shows the
  search is for a person to confirm (said in the remediation text).
- Severities chosen by us (spec gives none): BLOCKER for R-INT-FAIL and R-APPROVAL, INFO for R-BNSS176 and
  R-META-MISSING, WARN for the rest. Parameters: custody gap 48 h, integrity recency 30 days.
- **Acceptance:** `make compliance-check` (running stack) creates a case whose search task has only a photo:
  R-BNSS105 warns, names the task, cites BNSS §105 from the corpus; a second task with a video is not flagged.
  The same is in `test/compliance.e2e.test.ts`, with negative tests (analyst/officer 403, Part A by FSL 403,
  Part B by police 403, stale version 409, incomplete FINAL 422, DB UPDATE refused).
- **Web:** Compliance tab on the case page (shown when `can.viewCompliance`); s.63 certificate panel on the
  evidence page with the printed text, inline blanks (dashed violet = suggestion, amber = still needed), facts on
  record with their sources, Save draft / Mark ready to sign, read-only for others.
- Deviations: template and rules live under `apps/api/src/modules/legal/` (spec says `legal/…`), like the P3.3
  TypeScript move; the API build now copies `src/**/*.yaml` to `dist` (`copy-assets.mjs`) and `yaml` is a runtime
  dependency. Certificate values travel as `{text, ticks}` maps (the Dart generator cannot handle a
  string-or-list union). The mobile task cache skips rows from older app versions that lack `kind`.
- **Not done:** browser review of the two screens at 1024/1440/1920 (the seed password could not be read in
  this session; needs the maintainer to sign in to the preview). Once an FSL analyst returns an item to police they
  can no longer edit its Part B (only the current holder can). No PDF output yet: that comes with the P3.5 dossier.
- Stored BNSS §105 title reads "audio- video" (line-break hyphen from the Gazette text); add to the title gaps.

### 2026-12-08 — P3.3 legacy Acts (IPC, CrPC, IEA)

- Source: India Code consolidated prints as republished by **WIPO Lex** (IN158/IN160/IN162, amended up to Act 34
  of 2019). India Code itself was down (504) and the Odisha Police copies the maintainer approved were
  unreachable (connection refused, also for the maintainer); WIPO's files are India Code's own print, so better
  provenance than a state reprint. Recorded as non-official copies in `docs/legal/sources.yaml`.
- Parser additions (India Code prints): body may start at "Preamble.—WHEREAS"; numbered footnotes at column 0
  dropped when section starts are indented; amendment-bracket starts (`1[24.`, `1[17 “Government”`), footnote
  marks glued to numbers (`1161.`, `1138A.`), `376AB.Punishment`, hyphenated `171-I.` (stored `171I`).
  **State amendments are excluded**: when an arrangement of sections exists, only its sections can start a
  section, and text after a "STATE AMENDMENT" heading is skipped to the next central section (e.g. Gujarat's
  IPC 379A "Snatching" is not loaded as IPC).
- Checks: every section in each Act's arrangement table is parsed (IPC 575, CrPC 535, IEA 185; BNS still 358);
  per-section word counts match the print (state blocks and footnotes excluded); both sides of all 1,262
  NCRB mappings resolve to loaded text.
- `make legal-ingest REPARSE=1` rebuilds rows of already-loaded files after a parser change (same source record;
  rows are derived data). Used once to refresh all nine sources.
- Repealed IPC sections keep guessed titles like "[Trade Mark.] Rep" (22 parser warnings; harmless).

### 2026-12-08 — P3.3 old→new mapping tables (NCRB)

- Source: NCRB (MHA) Sankalan portal section tables `SectionTable{BNS,BNSS,BSA}.html`, registered with
  `format: ncrb-html` and parsed straight from the downloaded HTML (`ncrb-table.ts`; nothing hand-transcribed).
  Each page holds the table twice (new→old, then old→new); only the first is read. Rows: IPC→BNS 541, CrPC→BNSS
  540, IEA→BSA 181; every target section exists in the loaded Acts. Spot checks: IPC 302→BNS 103, 379→303(2),
  498A→85/86, CrPC 154→BNSS 173, IEA 65B→BSA 63. Sub-section detail is kept in the mapping note.
- 4 parser warnings, all editorial lines in the table (e.g. "(reference to 'Indian coin' removed)"), not mappings.
- Deleted old sections (e.g. IPC 309) have no target; the old→new lookup shows "no correspondence".
- Legacy Act texts: see the legacy Acts entry above.

### 2026-12-08 — P3.3 first real corpus (BNS, BNSS, BSA)

- India Code was unreachable from here (504 / timeouts). Sources registered in `docs/legal/sources.yaml`:
  **BNS**: India Code consolidated text "as on 6 Oct 2025", file supplied by the maintainer.
  **BSA**: Gazette of India Extraordinary No. 55 of 25 Dec 2023, as hosted by NCRB (MHA); this is the text as enacted.
  Neither file is in git (`infra/.data/legal/`); each is pinned by its SHA-256.
- **BNSS**: Gazette of India Extraordinary No. 54 of 25 Dec 2023, via NCRB (as enacted). All 531 sections, 0 warnings,
  no statutory words lost. An Indian Kanoon copy was also offered and rejected (it says it "could not be verified").
  Gazette parser fixes for it: right-margin Act citations no longer mark a page as right-note; 2 aligned note lines
  suffice; plain-page notes must be a run of short lines ending in a full stop.
- Parser: also accepts `255.—Title` and a doubled dash. New `layout: gazette` (`gazette.ts`) for Gazette prints:
  marginal-note titles (left/right column per page, glued notes), drops page headers, masthead and Act-citation
  notes; `pdftext.py` now separates pages with `\f` and reads pages that layout mode cannot read in plain mode.
- Checks: every section number present, 0 parser warnings for both Acts; a word count of the printed body against
  the stored sections loses no statutory words (only the enacting formula, masthead, PART headings).
- **Known gap:** about 10 BSA titles miss a middle fragment of the marginal note (e.g. §§ 3, 35, 36, 73, 120, 128,
  141, 151, 159) and BNSS §§ 145, 209, 210, 245. Section texts are complete; titles only affect ranking and
  display. Fix before the demo.
- The BSA Schedule (the §63(4)(c) certificate) is in the same Gazette file. It is the primary source for the P3.4
  `[VERIFY]` Schedule fields.

### 2026-12-07 — P3.3 Legal corpus & RAG (pipeline; corpus pending)

- Registry `docs/legal/sources.yaml` (empty; field guide inside). `make legal-ingest` refuses the whole run if any
  file's SHA-256 differs; re-runs with the same files change nothing; a new file for an Act becomes current and the
  old version is kept. PDFs → text via `services/ai/lawvault_ai/legal/pdftext.py` (pypdf layout mode).
- Parser (`apps/api/src/modules/legal/parse.ts`): skips the arrangement table (body starts at "BE it enacted"),
  chapters, `103. Title.—text`, increasing numbers only (gaps ≤ 6 warned), stops at the Schedule, splits sections
  > 1800 chars by sub-section. **Only tested on a synthetic fixture** — check its warnings and a sample of sections
  > against the printed Act on the first real ingest; the layout of the real PDFs may need parser tweaks.
- Tables `LegalSource`, `LegalSection` (generated weighted tsvector + title trigram index), `SectionMapping`
  (migration `20261211090000_legal_corpus`, adds `pg_trgm`).
- API: `GET /legal/sources`, `GET /legal/search`, `GET /legal/sections/{act}/{section}`, `GET /legal/map?old=IPC-302`,
  `POST /cases/{id}/legal/suggest` (case.view; audited). Retrieval = exact citation lookup + Postgres full text +
  title trigram, reciprocal rank fusion (k = 60). Every suggestion is post-checked against stored sections
  (`droppedUncited`). Low-confidence flag when the top hit matches < 2 terms. Notice "Suggestion for review —
  verify with qualified counsel".
- Deviations: (1) no bge-m3 vector leg yet — no embedding model is pinned in `models/registry.yaml` (downloading
  one needs approval); (2) ingest/retrieval live in the API (TS) rather than `services/ai/legal` (spec §7), with only
  PDF extraction in Python; (3) suggestions are retrieval-only (matched terms as the "why"), no LLM grounding yet.
- Web: Legal page (search with act filter, section reader with source URL + file hash, old→new lookup, loaded
  sources, empty-corpus notice) and a case **Legal** tab with suggestions marked "Suggested for review". Mobile:
  "Legal quick reference" search from Me.
- E8: `make eval-e8` (Recall@5/10, MRR, citation validity → `eval/results/e8_legal.json`) reading
  `eval/datasets/e8/questions.yaml` — empty: gold questions must be prepared with faculty/legal input.
- Tests: API 511 pass, web 50, mobile 52 + analyze clean. Not run: real corpus, E8, Playwright.
- **Blocker (resolved 2026-12-08):** official files. See the 2026-12-08 entries.

### 2026-12-07 — P3.2 Map & tasking

- API: `Task` table (migration `20261210090000_tasks`; plain case data, audited, not on the ledger). Routes
  `GET /cases/{id}/map`, `GET|POST /cases/{id}/tasks`, `GET /tasks/mine`, `PATCH /tasks/{id}`,
  `POST /tasks/{id}/complete` (idempotent: a repeat returns the DONE task). Assignee must be an active case member.
  Completion links chosen evidence plus captures whose manifest named the task. Policy actions `task.manage`
  (investigator member / supervisor) and `task.complete` (the assignee).
- Map payload: points carry location source, accuracy, capture time + source and collector; items with no location
  go to `noLocation` (never placed, never blocked). Conflicts = open `LOCATION_TIME_CONFLICT` screening flags plus
  a server travel-speed check (same device/collector, net of accuracy radii and time uncertainty, > 70 m/s and
  > 1 km). Those two thresholds are engineering choices, not spec values.
- Web: case tabs Map (react-leaflet, OSM tiles via `VITE_MAP_TILE_URL`; GPS solid / network hollow / EXIF dotted /
  manual dashed, accuracy halos, task circles by status, source filters, time slider + playback, no-location tray,
  conflict list, "Drop a task" with assignee/due) and Tasks (list, mark done, cancel/reopen). Leaflet is lazy-loaded.
- Mobile: Tasks screen shows "Assigned to you" from `/tasks/mine`, cached in the SQLCipher queue DB (`CachedTasks`,
  schema v2) for offline use; overdue recomputed on the phone; "Mark done" online. Map screen uses flutter_map with
  open tasks and the officer's own captures (accuracy halos); captures without location are counted, not placed.
- Tests: API 499 pass (policy matrix incl. task actions, tasks e2e), web 50 pass, mobile 51 pass + analyze clean.
  Not run: Playwright, goldens (no design-system component changed), phone.
- Not done: heat/cluster layer, community colouring, offline tile cache, choosing a task when capturing on the phone
  (the manifest's `taskId` is supported server-side but the capture screen does not set it yet), offline queueing
  of "Mark done".

### 2026-12-07 — P3.1 Approvals & legal hold

- Chaincode `core/approval.go`: CreateApproval / DecideApproval / CancelApproval / GetApproval. Required count fixed
  on-chain (DISPOSITION = 2, others 1), expiry 72 h from tx time, supervisor-only decisions from the requester's org,
  SELF_APPROVAL and DUPLICATE_APPROVER refused. Gated steps consume an approval in the same tx (used once):
  Police → other-org transfer by a non-supervisor, legal hold set by a non-supervisor, every hold release, new
  `DisposeEvidence` (blocked by LEGAL_HOLD). Coverage 75 %.
- API: `Approval` table mirrored from receipts (migration `20261209090000_approvals`), `/approvals` (list pending/mine,
  create, decide, cancel), custody `legal-hold`, `legal-hold/release`, `dispose`; timeline exposes `legalHold`,
  `can.*` and per-step `approvals` state. `CUSTODY_APPROVALS` flag removed (approvals always on). Policy action
  `evidence.dispose`. SEALED content opens only under the caller's own approved SEALED_ACCESS request.
  Disposition crypto-shreds: after DISPOSED commits every wrapped DEK is replaced by `SHREDDED` and content returns 410.
- Web: Approvals inbox (waiting for me / my requests, approve, reject with note, withdraw); custody panel gets
  request-approval flows, legal hold badge, hold/release/dispose dialogs.
- Seed: second supervisor `rohan.supervisor` (two-person rule needs two approvers besides the requester).
  `make demo` now requests and approves the Police → FSL transfer.
- Tests: chaincode pass; API 463 pass; web unit 50 pass. Playwright and mobile not re-run (no mobile change).
- Not done (simplifications): ~~approval policies are constants~~ (`approval_policies` table since 2026-12-12); no `approval-expiry`
  job (EXPIRED is derived on read); watermarked previews not built (sensitivity labels exist; RESTRICTED/SEALED
  previews are not watermarked yet); create POST /approvals has no Idempotency-Key (duplicates refused with
  ALREADY_REQUESTED); Fabric network needs the chaincode redeployed (`make fabric-reset` or upgrade) to get the
  new functions.

### 2026-12-04 — Phase-2 full test pass

- `make lint`: clean (TS lint + typecheck + Prettier, ruff + mypy, dart format).
- `make test`: API 435, web 50, design tokens 124, API client 9, lv-crypto 30, AI 51, mobile analyze + 48 widget/unit
  (1 skipped) — all pass. `make test-cc`: pass (core 73 % coverage).
- Playwright (`make test-web`): 94 pass. The two evidence-detail 1440 px baselines (dark/light) still showed the P1.4
  layout (no Phones nav, no Content/Extracted/Screening-flags tabs, no Fingerprint panel); re-generated after
  checking the new screenshot is the intended page. API calls in that test are mocked, so the baseline is stable.
- Mobile goldens on Windows (`make test-mobile-goldens`): 8 pass. `jcs_test.dart` failed to load on Windows
  because `mobile-sync` mirrored only `apps/mobile`; it now also mirrors `packages/contracts/test-vectors`.

### 2026-12-04 — P2.6 Tamper screening

- Rules `tamper-rules-1` (`lawvault_ai/tamper/rules.py`) run in the worker after content analysis, recorded as a
  `tamper` provenance run with every tolerance in its config: EXIF time vs device claim (±5 min, IST assumed when
  EXIF has no offset) and vs server receipt, EXIF GPS vs app fix (max 250 m, 3× accuracy), editing software tags,
  PDF modified-before-created, container vs extension / declared type, video keyframe resolution changes (new
  `video_segments` step), ELA region score. Screening errors never fail or block the job.
- ELA score `ela-block-1`: block resave error ÷ edge energy; threshold 0.80 = clean FPR ≤ 5 % on the
  calibration split. E3 (`make eval-e3-tamper`): held-out clean FPR 0.027, splice detection
  0.020, ROC-AUC 0.669 — reported as weak, kept as an examiner aid.
- API: `Anomaly` (Prisma, migration `20261208090000_anomalies`), worker endpoint
  `POST /internal/analysis/jobs/:id/anomalies` (OPEN flags replaced per rule; reviewed ones kept),
  `GET /cases/:id/anomalies` (open / reviewed / all, per evidence), `POST /anomalies/:id/review`
  (dismiss / escalate / confirm, note required, final states 409). Policy `analysis.run`; audited. Job start
  payload now carries the capture/location/receipt claims.
- Web: "Screening flags" tab on the case page and evidence detail — "Flagged for review" with engine, rule, version,
  what was compared and limitations; reviews without optimistic updates.
- Tests: AI 51 (rules fire on injected inconsistencies and stay quiet on clean data, JCS-stable config),
  `anomalies.e2e` (flags, review states, re-run keeps reviewed flags, audit); `make tamper-check` live: edited
  photo → editing-software + exif-after-receipt, renamed JPEG → container-vs-extension, clean photo → none,
  edited item stays registered, escalation recorded.
- Fixed on the way: Python wrote integral floats (250.0) in run configs, which the API's RFC 8785 hash writes as
  250 → configSha256 mismatch (422); configs now keep integers integral, with a regression test.

### 2026-12-04 — P2.5 Evidence graph

- Candidate retrieval (`lawvault_ai/graph/candidates.py`): same case + any shared block — time (4 h buckets ±1;
  ADR-008), geohash-6 cell/neighbours, entity, device, collector, pHash LSH (4×16-bit bands), SHA-256. The worker
  now scores candidates only.
- Graph (`graph/store.py`, `build.py`): Neo4j 5 schema of §13.5 (Case, Evidence incl. derivatives, Device, Person,
  Location geohash7, Entity, Event; IN_CASE, CAPTURED_BY, COLLECTED_BY, AT, MENTIONS, DERIVED_FROM, SAME_HASH,
  NEAR_DUPLICATE, TEMPORAL_NEAR, CORRELATED, PART_OF). Every edge has `provenance` and a source pointer
  (field, analysisRunId/jobId, suggestionId + model version + reviewer). The worker rewrites a case's subgraph
  after each correlation run.
- Reconstruction (`reconstruct.py`): Louvain (seed 7) over confirmed + suggested ≥ 0.7 links (never rejected);
  time-ordered event chains citing the link for each step, untimed items as gaps, impossible travel (> 150 km/h)
  flagged.
- Access: AI service `GET /graph/cases/{id}` (service token) ← API `GET /cases/{id}/graph` (`correlation.review`,
  audited `graph.view`, response validated). Web: Graph tab (Cytoscape.js, lazy-loaded; observed solid, suggested
  dashed, confirmed double; node/edge details with provenance; candidate event chains as text).
- E2 (`make eval-e2`, docs/evaluation/E2-graph-scale.md): at N = 2 000, 8455 candidates of
  1999000 pairs (reduction 0.9958), true-pair recall retained
  0.80, links found 0.477 (all-pairs equal where measured),
  scoring 0.61 s vs ~81 s extrapolated all-pairs.
- Tests: AI 41 (blocks, communities/chains/impossible travel, rows with provenance, live Neo4j round trip);
  `make graph-check` live: every edge traceable, officer denied.

### 2026-12-04 — P2.4 Learned correlation

- Features (spec §13.4 B, `lawvault_ai/correlation/features.py`): graded time/space (Δt, distance, geohash-6/7),
  device/collector/hash, pHash distance, text TF cosine, shared entities (plates, phones/UPI/IMEI), object Jaccard,
  media-type pair; NaN + `*_both` presence flags for every signal. Same-case deliberately not a feature.
- Model (`learned.py`): XGBoost multi:softprob, tempered class weights, grid by grouped out-of-fold log loss,
  per-class isotonic calibration (JSON breakpoints, no pickles), operating point per ADR-007, TreeSHAP reasons via
  XGBoost `pred_contribs`. Versioned registry `services/ai/models/correlation/<version>/` (manifest: data snapshot
  hash, label provenance, OOF metrics, model hash checked on load; `CURRENT` pointer).
- Data: generator v2 adds simulated content signals on a separate random stream (P1.7 metadata and baseline numbers
  unchanged, verified).
- E1 (`make eval-e1`, docs/evaluation/E1-learned-correlation.md + reliability diagram): 30 cases, 14 233 scored
  pairs, 5-fold GroupKFold by case. Supplementary P/R: baseline 0.46/0.09, learned metadata 0.71/0.25, learned
  full 0.75/0.35; macro-F1 0.56 → 0.77; ECE 0.006; no-flags ablation 0.74 macro-F1.
- Production: the worker re-scores a case after each analysis job (or on `POST /cases/{id}/correlations/run`),
  posts suggestions with probabilities, uncertainty and reasons; reviewed pairs are never overwritten.
  API: `GET /cases/{id}/correlations?queue=suggested|uncertain|reviewed`, `POST /correlations/{id}/review`
  (CONFIRM / REJECT with corrected relation / INCONCLUSIVE; audited) — reviews are investigator labels pulled by
  `make retrain`. Web: Correlations tab on the case (suggested, "Help the model", reviewed; pair compare; no
  optimistic updates).
- Tests: AI 37 (features, fit/calibration/thresholds/persistence/tamper refusal, API-item scoring); API e2e
  `correlation.e2e.test.ts`. Live: `make analysis-check` case scored by the host worker.

### 2026-12-03 — P2.3 Content intelligence

- Jobs (spec §13.1): ingest of every original adds an `AnalysisJob` and a message on the Redis stream `lv.jobs`
  (on when `AI_SERVICE_TOKEN` is set). The worker (`services/ai/lawvault_ai/content`, group `ai-workers`,
  at-least-once, pending jobs reclaimed after 15 min, 3 attempts) talks to service-token-guarded internal
  endpoints: start → verified plaintext over a signed, expiring link (audited key release, integrity checks
  recorded) → re-hash and refuse anything that is not the registered original → steps → derivatives → runs → finish.
- Pipelines by media type: image = EXIF (exiftool, worker paths stripped), pHash/dHash/aHash, ELA heatmap (JPEG,
  "screening signal"), Tesseract OCR eng+hin+kan, YOLO26n objects, plates (vehicle crops → OCR → Indian format with
  positional O/0-style corrections flagged); video = ffprobe, scene keyframes (`gt(scene,0.3)`, ≤1/s, ≤12),
  objects/plates on keyframes, Whisper on the audio track; audio = Whisper (VAD, segments); PDF = text layer +
  metadata (pypdf); text = decode; all text → regex entities (phone, email, UPI, IMEI with Luhn, IP, MAC, vehicle).
  Unknown formats → `SKIPPED_UNSUPPORTED`. A failing step is recorded FAILED with its reason; the rest still run.
- Provenance (spec §13.2): one `AnalysisRun` per step with tool/version, model + revision + weights SHA-256 (the
  worker refuses unpinned or mismatched weights), config + its JCS SHA-256 (checked by the API), input = original
  SHA-256, output hashes; idempotent on (job, pipeline).
- Derivatives (keyframes, plate crops, ELA heatmaps) are evidence of their own: LVENC1 on IPFS + S3, code
  `LV-EV-…-Dnn`, kind DERIVATIVE / source DERIVED, `RegisterEvidence` with `parentId` under the parent's holder;
  `DerivativeLink` keeps job/pipeline lineage. Case evidence lists show originals only.
- API: `GET/POST /evidence/{id}/analysis` (view needs content access; re-run needs `analysis.run`). Web: Extracted
  tab on evidence detail (suggestions tagged as such, provenance per step, derived files with ledger status).
- Tests: AI 31 (plates/entities/provenance goldens, rendered-fixture OCR/EXIF/ELA/pHash goldens, fake-API job runs,
  hash-mismatch refusal); API e2e `analysis.e2e.test.ts`; web 50. Live `make analysis-check` (photo, video, text
  fixtures generated per run): 32/32 — original hash unchanged, every run tied to it, all derivatives on the
  ledger, plate + phone read, 3/3 keyframes, pinned YOLO26n and faster-whisper-small used.

### 2026-12-03 — P2.2 Offline-first sync

- Fix: the unanchored `evidence/` ignore rule had kept the API evidence module, web evidence feature/route and the
  generated evidence clients out of git since P1.2; anchored to `/evidence/` and committed them.
- Mobile queue: each capture is encrypted on the phone into LVQ1 files (AES-256-GCM per 1 MiB chunk, chunk index as
  AAD, random access for resume) and tracked in a drift + SQLCipher database (`captures`, `sync_log`,
  `cached_cases`); both keys live in Keystore/Keychain-backed secure storage. The camera's plaintext temp copy is
  deleted once sealed; the encrypted copy is deleted only after REGISTERED.
- `SyncEngine`: declare (signed: `POST /captures` keyed by captureId; unsigned: idempotency key captureId or
  captureId.generation) → tus HEAD/PATCH from the server offset (offset persisted per chunk) → sealed → on the ledger.
  Permanent refusals stay as `failed` with the reason; others retry with backoff; expired uploads re-declare.
- Triggers: app start, connectivity regained, every minute while items are pending, "Sync now", and workmanager every
  15 min when the app is closed (skipped while the app's heartbeat is fresh, so the refresh token is never rotated
  twice at once). Capture works offline from the cached case list. GPS fix (8 s budget) goes into the manifest.
- API: replaying a signed capture whose upload expired or failed for a non-integrity reason reopens that upload.
- Queue screen: per-item state, signed/unsigned, progress, error reason, Retry now; Sync now with online status.
- Tests: 4 engine tests (offline → reconnect registers once; new engine resumes without resending bytes; 10 dropped
  attempts → one upload, one evidence item; permanent refusal stays failed) — mobile 48 pass, analyze clean;
  `make capture-check` adds 10 interrupted re-declares → one upload; debug APK builds. API e2e expectation updated
  for the `tsaToken` missing-field flag that P2.1 adds when no TSA is configured.

### 2026-12-03 — P2.1 Secure Capture

- Devices: supervisor issues a one-time enrolment code (hashed, 15 min) → the phone generates a P-256 key in
  StrongBox/TEE (Android Keystore, attestation challenge = the code) or the Secure Enclave → `POST /devices/register`
  stores key + attestation chain and records it on the ledger device registry (`RegisterDevice` via the outbox;
  device ACTIVE once committed). Revoke (owner or org supervisor) blocks captures at once; `RevokeDevice` follows.
- Captures: manifest v1 is JCS-canonicalised and signed on the phone; `POST /captures` checks device trust (403
  `DEVICE_NOT_TRUSTED`), the ECDSA signature (422 `SIGNATURE_INVALID`, audited), manifest ↔ request consistency,
  replays idempotently (200) and refuses a reused id with another manifest (409). The bytes then use the existing
  tus upload; ingest re-checks the device, takes an RFC 3161 token over the SHA-256 from the self-hosted TSA
  (`infra/tsa`, OpenSSL), stores capture time / notes / missing fields as device claims and registers
  `DEVICE_SIGNED` evidence with `deviceId`, `manifestSha256`, `tsaTokenSha256`. A TSA outage does not block
  ingest: the item is flagged `missingFields: tsaToken`.
- Chaincode: `RegisterEvidence` refuses `DEVICE_SIGNED` without a registered, unrevoked device (Go test added).
- TSA client (`apps/api/src/modules/capture/tsa.ts`) is dependency-free DER and verifies imprint, nonce,
  messageDigest, signature, timeStamping EKU and the chain to the TSA CA; `GET /evidence/:id/tsa` re-verifies.
- Mobile: `SecureCapturePlugin` (Kotlin + Swift), Dart JCS (passes all shared vectors), Me → This phone (enrol /
  status), and the capture queue signs when the phone is enrolled (else the P1.6 unsigned path).
- Web: Phones page (supervisor issues codes, revokes; officers see their own) and a Trusted timestamp row on
  evidence detail.
- Live on Fabric (`make capture-check`): enrol → signed capture → replay 200 → tampered manifest 422 → reused id
  409 → DEVICE_SIGNED on the ledger with a verified TSA token → revoke → 403. `make tsa-verify` → openssl
  "Verification: OK".

### 2026-12-03 — P1.8 Phase-1 demo polish + Phase-1 test pass

- `make demo` (needs `make up`, `make fabric-up`, `make seed`): rebuilds the API, then signs in Police / FSL /
  Court personas and runs register → transfer (wrong-org accept 403) → retrieve + verify → unauthorized denied →
  QR verify (match / one-byte mismatch) → `sim-tamper` → MISMATCH, content 409, ledger fingerprint intact, custody
  history intact. Each run creates a fresh demo case (`make seed` stays personas-only). Live: all checks pass, 5.4 s
  for the story (78 s including the API rebuild).
- `GET /ledger/status` (probe cached 10 s; a chaincode "not found" counts as reachable) + backlog counts; the web top
  bar shows connected / queued / unreachable instead of the P1.0 placeholder.
- Phase-1 full pass: `make lint`, `make test` (TS, API e2e, AI, mobile 34), `make test-cc` (core 72.7 %), Playwright
  94 — all green.

### 2026-12-03 — P1.7 BlockFECS baseline

- Rule values read from the paper (MathJax source of Algorithm 1, §2.3.2, Table 2) into
  `services/ai/config/baseline_blockfecs.yaml` with citations: weights 0.40/0.30/0.15/0.10 + hash 1.00, Δt 3 min,
  Δm 30 m with simLoc = max(0, 1 − d/30), Duplicate on hash, Related ≥ 0.70, Supplementary ≥ 0.40. Gaps (missing
  fields score 0, Earth radius) in ADR-006. `lawvault_ai/correlation/baseline_blockfecs.py` + 7 unit tests.
- Synthetic generator v1 (`eval/datasets/synth`): three Indian templates, labels from generation (case, phase,
  source), `clean` and `paper` (§3.1.1 stress tests) noise profiles; outputs git-ignored, deterministic by seed.
- `make eval-baseline` → `docs/evaluation/E1-baseline-blockfecs.md` + `eval/results/e1_baseline_seed7.json`.
  Clean: Supplementary P/R 1.00/0.16 (paper reports 0.90/0.17), macro-F1 0.76. Noisy: Supplementary 0.48/0.10,
  macro-F1 0.62.

### 2026-12-03 — P1.6 Basic Flutter mobile capture

- Capture tab: pick an open case, optional title, Photo / Video with the system camera (`image_picker`); loading,
  empty, offline, permission-denied (API 403 and camera access) and error states.
- Upload queue (in memory; the encrypted persistent queue is P2.2): SHA-256 on the phone (streamed, `crypto`) →
  declare (`POST /cases/{id}/uploads`, idempotency key kept per item) → tus 1.0 PATCH in 4 MiB chunks with HEAD
  resume and backoff → wait sealed → wait for the ledger. Queue tab shows stage, progress, HashGlyph, Retry.
- Tasks tab: custody transfers waiting for me with Accept / Reject (reason dialog) — the P1.4 "accept also on
  mobile" item. Server result only, no optimistic update; QUEUED is said as such.
- Verified live from WSL (`LV_TOKEN=… LV_CASE=… flutter test test/features/capture`): a 9 MB file hashed in Dart,
  sent over tus, sealed and registered as LV-EV-2026-000004 with the phone's hash. Mobile suite 34 pass.
- Open: the on-phone run (camera → web shows the same hash) needs a device via `make mobile-run`. Mobile captures
  are stored with source `WEB_UPLOAD` (unsigned upload) until device signing (`DEVICE_SIGNED`) lands in P2.1.

### 2026-12-03 — P1.5 QR verification (ledger-only)

- Token (spec §15.3): `base64url(JCS{t,id,h,k} ‖ Ed25519 sig)` — kind, record id, first 16 hex of the SHA-256, key id;
  no PII. Signer in the API (`QR_SIGNING_KEY_PATH`, created by `bootstrap-env.sh` at `infra/.data/keys/qr-ed25519.pem`;
  ephemeral in dev/test if unset); parser/verifier in `lv-crypto-ts` (canonical-only, so one payload has one token).
- API: `POST /evidence/{id}/qr` (viewMeta, item must be on the ledger, audited) → `{token, url}`. Public, no login,
  30/min/IP: `GET /public/verify/{token}` (registered facts re-read from the ledger: CONFIRMED / DIFFERS / UNAVAILABLE;
  custody event count, last integrity check, `anchor: null` until P3.6) and `GET /public/keys`. Public routes live under
  `/api/v1/public/…` (the spec sketch says `/public/v1`). Fastify `maxParamLength` raised to 1500 for the token.
- `apps/verify-portal` (Vite + TS, no framework, 11 KB gz JS): checks the signature against `/public/keys` in the
  browser, shows the facts, hashes a dropped file locally (streamed, with progress) → Match ✓ / Mismatch ✗; offline,
  invalid, forged, rate-limited and unreachable states. Web: "Verification QR" dialog on evidence detail; `/verify`
  page opens a pasted link in the portal.
- Verified live without login: original → ledger CONFIRMED, file MATCH; one-byte-altered copy → MISMATCH; the tampered
  item (sim-tamper) shows integrity MISMATCH while its registered fingerprint is still confirmed; forged token → 404;
  issuing without login → 401.
- Open: dossier tokens (`t: 'dos'`) are parsed but not issued until dossiers exist (P3.5); key rotation is one active key.

### 2026-12-03 — P1.4 Custody & timeline UI

- Web: evidence detail shows the live CustodyChain (ledger events, corrections as annotations), the pending step with
  Accept / Reject / Cancel, a Transfer dialog, queued/refused ledger submissions, a new `LedgerReceipt` (+ story) and a
  MISMATCH alert. New Custody page (`/custody`): transfers waiting for me + items I hold. Results come back from the
  server after the ledger answered (no optimistic updates); QUEUED says it is not in effect yet.
- API: `GET /custody/inbox`.
- `make sim-tamper EV=<code>` (dev only): flips a byte in both stored ciphertexts (IPFS re-add + repointed locator,
  new S3 object version). Verified live: verify → MISMATCH on both copies, content 409, custody timeline intact.
- Open: mobile accept (spec: "accept also on mobile") moves to P1.6; a FAIL is recorded on the ledger only when a
  plaintext hash was computed (tampered ciphertext fails authentication first, so it is not); top-bar ledger status is
  still the P1.0 placeholder (P1.8).

### 2026-12-03 — P1.3 Fabric network & chaincode

- Network (`blockchain/fabric/network`): Fabric 2.5.16, Police/FSL/Court peers + one Raft orderer, CouchDB,
  `evidence-channel` via channel participation, chaincode-as-a-service (`lawvault/chaincode:dev`). `network.sh
up|deployCC|down|reset`; redeploys with the next sequence when the chaincode sources change. Generated crypto lives
  in git-ignored `infra/.data/fabric`.
- Chaincode (Go, `core` package independent of the shim + contractapi adapter): RegisterEvidence (duplicate-hash
  flag), history/case/hash queries, transfer initiate/accept/reject/cancel, FSL examination, court submit/ack,
  integrity check, legal hold, correction, audit batch, device registry, dossier stub. Idempotency keys, tx
  timestamps only, `CODE: message` errors.
- API: `LedgerPort` (FabricLedger via Fabric Gateway, one identity per org; MockLedger for tests), transactional
  outbox + worker (ordered, backoff, rule errors fail the row), CustodyEvent mirror (append-only), custody endpoints
  (`/evidence/{id}/custody…`), evidence-level sharing so the holder/recipient org can work on the item, manual
  verification by the holder recorded on the ledger. Ingest enqueues RegisterEvidence with the seal.
- Verified live: upload → on ledger in ~1 s; Police → FSL transfer + accept in blocks 9–10; wrong-org accept refused;
  ordered history incl. INTEGRITY_VERIFIED. API e2e 17/17 (evidence + custody), chaincode tests pass.

### 2026-12-03 — P1.2 Cases & evidence

- API: cases (per-year `LV-CASE-YYYY-NNNN` codes, members with case roles, sensitivity), evidence
  (`LV-EV-YYYY-NNNNNN`), tus 1.0 resumable uploads (encrypted quarantine, declared SHA-256 checked server-side),
  LVENC1 streaming AES-256-GCM with per-case Vault Transit KEKs, primary private IPFS Cluster (replication 2) + S3/MinIO
  object-lock replica, read-back verification at seal, append-only IntegrityCheck, verify-then-stream content reads with
  replica fallback, KEY_RELEASE audit events. Evidence ends RECEIVED / VERIFIED / `onLedger=false` until P1.3.
- Web: cases list + create dialog, case workspace (evidence grid with search/type filter + infinite scroll, members
  panel, drag-and-drop upload with in-browser hashing in a worker), evidence detail (fingerprint, metadata with honest
  "missing" fields, stored copies, run integrity check, view-and-verify re-hashes bytes client-side). New
  `LedgerStatus` component + story.
- Verified live: 9 MB upload pinned on 2 IPFS peers + S3 object lock; tests API 426, web 50, Playwright 87 all green.

### 2026-12-03 — P1.1 finished (web + mobile clients)

- Web (`apps/web`): real sign-in (password → TOTP; first sign-in shows a QR + manual key from `/auth/mfa/enroll`),
  access token in a non-persisted zustand store only, single-flight silent refresh via the `lv_rt` cookie +
  `X-CSRF-Token` (from `lv_csrf`), `_app` route guard with a sanitised `redirect`, role-gated nav (Admin =
  SYSTEM_ADMIN), account menu with sign-out, admin Users page (TanStack Table v9, react-hook-form + generated zod
  schema, Idempotency-Key per dialog opening, suspend / reactivate / sign out everywhere behind confirmations, no
  optimistic updates; loading / empty / error / offline / permission-denied states). New `Dialog` primitive + story.
  Vite proxies `/api` to the API (same origin, no CORS).
- API client: `lvFetch` never tries a silent refresh for `/auth/login|refresh|mfa/*` (no recursion);
  `@lawvault/api-client-ts/zod` export (orval zod target).
- Mobile (`apps/mobile`): sign-in screen (password → TOTP; enrolment shows the key with Copy, since a phone can't
  scan its own QR), `AuthController` (restore at splash, single-flight refresh, sign-out), refresh token in
  `flutter_secure_storage`, access token in memory, dio `SessionInterceptor` (request id, bearer, refresh-once retry),
  go_router guard (`authRedirect`), Me shows the user + Sign out. `INTERNET` permission added to the main manifest;
  cleartext HTTP allowed in **debug** builds only. Dev API URL `http://127.0.0.1:3000/api/v1` (override with
  `--dart-define=API_BASE_URL`); `make mobile-run` runs `adb reverse tcp:3000 tcp:3000`. Prod builds refuse to start
  without an `https://` API_BASE_URL.
- Tests: web 41 unit (+18) and 76 Playwright (login baselines regenerated after the UI change; new admin + dialog
  baselines; redirect, role-gating and axe on `/admin`); mobile 32 (+18); api-client-ts 8.
- This machine: Playwright Chromium + its apt libraries installed in WSL; all unchanged screenshot baselines match.
- Next: P1.2 Cases & evidence (web upload).

### 2026-12-03 — Handover to new maintainer (x64 Windows + WSL)

- Done: new dev machine set up (see HANDOFF.md "Second dev machine"); handoff known issues #1, #2, #3, #5, #6 fixed —
  API 389/389 (policy 366, auth e2e 19, health 3, redaction 1), tokens 124, lv-crypto-ts 27, web 23; lint, typecheck
  and format clean; pre-commit hook (gitleaks + prettier) active. `make migrate`, `make seed` wired; auth secrets +
  JWT key generated by `bootstrap-env.sh` and passed to the api container; `.dockerignore` files added.
- Decisions: per-machine mobile settings in git-ignored `local.mk` (`WIN_DIR`, `FLUTTER_WIN`) instead of hard-coded
  `D:\` paths; `make up` now runs `bootstrap-env.sh` (idempotent, backfills new `.env` keys) and `make migrate`.
- Resolved: collaborator (push) access granted; fixes pushed to `main` (4a73b2d).
- Verified on this machine: `make lint` and `make test` green (incl. Flutter analyze + 14 tests in WSL, AI 3 tests);
  `make test-mobile-goldens` passes on x64 Windows with the committed goldens (no regeneration needed). Mobile make
  targets now restore the Windows PATH (System32, Git, JDK) before calling Windows Flutter.
- Next: known issue #4 (`make api-client`), then the rest of P1.1 (web + mobile login/MFA, admin users UI).

### 2026-12-03 — P1.0 Foundations

- Done: toolchain check + version research; P1.0 plan approved; repo + §7 tree; Makefile (§23.2, stubs name their
  milestone); compose `core` (arm64 images, healthchecks, memory caps); CI skeleton; gitleaks pre-commit;
  ADR-000…004; design tokens → CSS / Tailwind v4 / Dart / Android colours + bundled fonts; SHA-256 + JCS test
  vectors (cross-checked by two implementations) + `lv-crypto-ts`; web shell, login, Storybook, Playwright;
  Flutter shell, splash, `/dev/gallery`, goldens (Windows); NestJS + FastAPI health services.
- Decisions: `material_ui` package instead of the deprecated `package:flutter/material.dart` (Flutter ≥ 3.47);
  plain `matchesGoldenFile` + font loading instead of alchemist; freezed/json_serializable/drift/dio added when
  first needed (P1.1/P1.6), not as unused deps.
- Verified (2026-12-03, WSL arm64):
  - `make up`: 11/11 core services healthy; API `/api/v1/health` ok; AI reachable only on the internal network
    (no host port); Postgres has postgis 3.7.0 + vector 0.8.7 + pgcrypto; Vault 2.1.2 dev unsealed; MinIO live;
    Neo4j 5.26.34; IPFS private swarm (0 bootstrap peers); 2 cluster peers; probe pinned on both and readable from
    ipfs1, then unpinned.
  - `make lint`: ESLint, tsc, Prettier, ruff, mypy strict, dart format — clean. `flutter analyze` — no issues.
  - `make test`: tokens 124, lv-crypto-ts 27 (incl. JCS cross-check vs python rfc8785), web 23, api 4, ai 3,
    mobile 14 — all pass.
  - Playwright: 65 pass (every story in dark + light with axe 0 serious/critical; shell + login at 1024/1440/1920).
  - Flutter goldens: 16 generated and verified on Windows (`make mobile-goldens`).
- Fixed during verification: cluster peers did not discover each other (mDNS blocked on the internal network) —
  cluster1 now bootstraps explicitly to cluster0; theme-animation race made light goldens identical to dark;
  narrow-phone overflows in TimeClaimChip / EvidenceCard list; axe contrast and accessible-name issues.
- Tools installed (user-level): Go 1.27.4 (`~/sdk/go`; fabric-contract-api-go v2 needs ≥ 1.26.7), Fabric 2.5.16 +
  CA 1.5.22 binaries (`~/sdk/fabric/bin`), Foundry (`~/.foundry/bin`), gitleaks 8.30.1, mkcert 1.4.4; Fabric 2.5.16,
  CA 1.5.22, ccenv/baseos 2.5.16 and CouchDB 3.5 images pulled for P1.3.
- Windows copy of the mobile app moved to `D:\Desktop\Dev\Flutter Dev\lawvault`.
- P2.3 prefetch (2026-12-03, not wired in yet): `services/ai` optional `content` dependency group (torch 2.15.0+cpu via
  the CPU-only index, faster-whisper 1.2.1, ultralytics 8.4.226, OpenCV 5.1.0, imagehash, pytesseract) installed with
  `uv sync --group content`; weights faster-whisper-small (rev 536b066, MIT) + YOLO26n (v8.4.0, AGPL-3.0) pinned with
  SHA-256 in `models/registry.yaml` and verified to load offline; system Tesseract 5.3.4 (eng/hin/kan), ffmpeg 6.1.1,
  exiftool 12.76 installed via apt. Ultralytics analytics disabled (`yolo settings sync=False`). Number-plate model and
  PaddleOCR still to be chosen in P2.3 from primary sources. Make targets use `uv run --inexact` so the optional group
  is not uninstalled.
- Next: P1.1 Identity & RBAC.
