# LawVault — Master Specification (`lawvault_specs.md`)

> **An AI-Assisted, Blockchain-Secured Digital Evidence Management and Investigation Support System**
> B.E. Final Year Project (2026–27) · Batch 04 · Dept. of CS&E, SJCE, JSS Science and Technology University, Mysuru
> Guide: Prof. Shwetha G N · Team: Aashrith M P (02JST23UCS002), Rishi Navroop (02JST23UCS089), S Nikhil Prabhu (02JST23UCS090), Pranav S (01JST22UCS115)

This document is the **single source of truth** for what LawVault is, how it is built, and in what order. It is written for both the human team and Claude Code. When the code and this spec disagree, either the code is wrong or the spec must be updated through an ADR (see §25). Never silently drift.

---

## 0. How to use this document

| If you are… | Read |
|---|---|
| Starting any session | §1, §4 (non-negotiables), §24 (current phase), then `docs/PROGRESS.md` |
| Working on the ledger | §9, §10, §8 |
| Working on the API | §11, §8, §20 |
| Working on the mobile app (Flutter) | §12, §19 (esp. 19.9), §11.9 |
| Working on the web workspace (React) | §19 (esp. 19.10), §11, §18 |
| Working on AI services | §13, §14, §16 |
| Building UI | §19 (design system is mandatory, not optional) |
| Writing tests or the evaluation | §21, §22 |

**Section map:** 1 Identity · 2 Problem & objectives · 3 Users, roles, organisations · 4 Non-negotiable principles · 5 Tech stack & decisions · 6 Architecture & flows · 7 Repository layout · 8 Domain model · 9 Blockchain layer · 10 Storage, cryptography & keys · 11 Backend API · 12 Field app & secure capture · 13 AI services (content, correlation, graph, anomaly) · 14 Legal intelligence · 15 Dossier & public verification · 16 AI copilot · 17 Resilience monitor · 18 Geospatial & tasking · 19 UI/UX design system · 20 Security & privacy · 21 Testing · 22 Evaluation · 23 Dev environment · 24 Phased roadmap · 25 ADRs & conventions · 26 Glossary · 27 References.

**Keyword conventions:** **MUST** = required for correctness/acceptance. **SHOULD** = expected unless an ADR says otherwise. **MAY** = optional/stretch. `[VERIFY]` = a fact (paper value, legal text, library version) that must be checked against the primary source before it is relied on. Never fill a `[VERIFY]` from memory.

---

## 1. Project identity

### 1.1 One-line positioning
LawVault is a secure, blockchain-backed digital evidence lifecycle and investigation-support platform. Its core preserves evidence references, integrity checks, custody and authorization history, tamper-evident from the moment of capture to the courtroom. Its research contribution improves how investigators **discover and interpret relationships across evidence** — using learned/adaptive correlation, graph exploration and content-aware inspection — while offline field collection, public verification, resilience monitoring, India-specific court-readiness support and a grounded AI copilot make the workflow usable end to end.

### 1.2 Novelty statement (use verbatim in reports)
“LawVault builds on blockchain-backed evidence custody by adding adaptive, explainable evidence correlation, graph-based multi-evidence exploration, content-aware inspection, offline-first field workflows, and India-focused court-readiness support. Its evaluation will test whether these additions improve weak-link discovery and investigative usability while preserving integrity, access control and auditability.”

### 1.3 Scope note (must appear in the app's About screen, dossier footer and report)
LawVault is an **investigation-support system**. It can preserve records and surface leads, but it **cannot by itself prove that evidence was truthful at collection or guarantee legal admissibility**. AI outputs are leads for human review. Legal references are review aids, not legal advice.

### 1.4 Base paper
Igonor, O. S., Amin, M. B., & Garg, S. (2026). *BlockFECS: A Blockchain-Based Proof-of-Concept System for Metadata-Driven Evidence Correlation in Digital Forensics.* Forensic Sciences 6(3), 59. DOI 10.3390/forensicsci6030059.

BlockFECS stores evidence metadata (timestamp, location, device ID, user ID, file hash) on Hyperledger Fabric and runs an off-chain weighted rule that labels evidence pairs **Related / Supplementary / Duplicate / Unrelated**. Reported on its controlled dataset: Related & Duplicate P/R/F1 = 1.00/1.00/1.00; **Supplementary P = 0.90, R = 0.17, F1 = 0.29**; sub-second transaction latency.

Limitations it reports (and which LawVault targets):
1. Fixed, hand-set weights (time 0.40, location 0.30, device 0.15, user 0.10) tuned for one accident scenario; no learning or sensitivity analysis.
2. Low weak-link (Supplementary) recall — 0.17.
3. Pairwise only — no clusters/event sequences; all-pairs cost O(N²).
4. Metadata only — file contents never analysed.
5. Limited scope — single cloud provider, synthetic dataset, web dashboard only, no legal support, no field capture, verification only inside the network.

These are results on the paper's dataset and protocol, not universal guarantees. LawVault reproduces a comparable evaluation where feasible and discloses dataset differences. **We do not promise a numeric improvement until experiments support it.**

---

## 2. Problem and objectives

### 2.1 Problem statement
How can investigators keep digital evidence **provably untampered from capture to court**, and quickly see **how hundreds of evidence items connect**?

Pain points:
- **Tampering & custody gaps** — paper registers and central databases can be edited silently by anyone with admin access; custody breaks are hard to prove.
- **Manual correlation** — investigators link CCTV, phone and device evidence by hand; weak but useful links are missed; timelines take days.
- **Weak/missing metadata** — strict rule matching misses links when timestamps, GPS, device IDs or user fields are absent or noisy.
- **Field constraints** — collection happens with unreliable connectivity.
- **No Indian legal or field support** — existing tools ignore BNS, BNSS and BSA (2023) and offer no offline capture.
- **Reporting burden** — assembling a traceable, court-ready custody record is manual.

Under the **Bharatiya Sakshya Adhiniyam, 2023**, electronic records are admissible, but their value depends on showing they were not altered and that custody is complete (BSA §63 certificate regime `[VERIFY]` exact wording against India Code).

### 2.2 Objectives (from synopsis — these are graded)
1. Build a permissioned blockchain platform on **Hyperledger Fabric** recording evidence and every custody event, tamper-evidently, across **Police, FSL and Court**.
2. Secure evidence **from the moment of capture** through device signing, encrypted IPFS storage and public anchoring, so outsiders can verify by **scanning a QR code**.
3. Develop a **learned, graph-based correlation engine** using metadata **and** content, and show improved weak-link recall over the BlockFECS baseline.
4. Provide **India-specific legal intelligence**: BNS/BNSS/BSA section suggestions, a **BSA §63 certificate**, and a **procedural compliance checker**.
5. Build an **offline-first mobile app** and an **investigator web workspace** with geospatial tasking and a **grounded AI copilot**.
6. **Evaluate** correctness, performance and scalability using the base paper's metrics.

### 2.3 Novelty matrix (12 items — every one MUST be traceable to a module, a phase and a test)

| # | Area | Base paper has | LawVault adds | Implementation | Module (§) | Phase |
|---|---|---|---|---|---|---|
| 1 ★ | Evidence correlation | Fixed weights; Supp. recall 0.17 | Learned correlation that improves with feedback and explains every link | BlockFECS rule re-implemented as baseline; pair features; XGBoost + calibration; SHAP reasons; active learning | 13.4 | 2 |
| 2 ★ | Correlation scope | Pairwise, O(N²) | Evidence knowledge graph + incident timelines | Neo4j; candidate retrieval by case/time window/geohash/entity; Louvain communities; time-ordered event chains | 13.5 | 2 |
| 3 ★ | Evidence analysis | Metadata only | Multimodal content intelligence | OCR (Tesseract/PaddleOCR), Whisper STT, YOLO object + number-plate, pHash near-duplicates; outputs are hashed derivatives | 13.3 | 2 |
| 4 | Integrity before upload | Only from upload | Secure Capture: signed on device at capture | SHA-256 at capture; hardware-backed key (Android Keystore/StrongBox, iOS Secure Enclave); RFC 3161 timestamp at sync; device keys on ledger | 12 | 2 (basic capture in 1) |
| 5 | External verification | Network members only | Public anchoring + QR verification | Merkle root of ledger events anchored hourly on Polygon Amoy (fallback OpenTimestamps); QR → read-only portal re-hashes file in browser | 9.8, 15.4 | 1 (QR, ledger-only) → 3 (public anchor) |
| 6 | Storage | Single cloud provider | Encrypted decentralised storage | AES-256-GCM before upload; private IPFS cluster + replica; only hash + CID on chain; key released after policy check | 10 | 1 |
| 7 | Organisations & access | 2 orgs, role checks | Police–FSL–Court network, privacy-scoped sharing, two-person approval | 3 Fabric orgs; Private Data Collections; endorsement policies; chaincode dual approval & legal hold | 9, 11.4 | 1 (orgs/PDC) → 3 (approvals/hold) |
| 8 | Legal support | None | AI legal-reference assistant | RAG over BNS/BNSS/BSA indexed per section; exact citations; IPC/CrPC/IEA → BNS/BNSS/BSA mapping | 14 | 3 |
| 9 | Court readiness | Transaction log export | BSA §63 certificate + compliance checker | Certificate auto-filled from ledger; rule engine flags gaps (e.g. missing BNSS §105 recording); signed PDF dossier | 14.5, 15 | 3 |
| 10 | Field operations | Web form | Offline-first capture + geospatial tasking | Flutter encrypted queue; idempotent resumable sync; map of evidence & tasks | 12, 18 | 1 (basic) → 2 (full offline) → 3 (map) |
| 11 | Investigator assistance | Results table | Grounded AI copilot | RAG over permitted case data; cites evidence IDs; same permissions; read-only | 16 | 4 |
| 12 | Misuse detection | Not addressed | Tamper screening + insider-threat alerts | ELA, metadata consistency, deepfake detector (flag only); Isolation Forest on audit logs | 13.6, 13.7 | 2 (screening) → 4 (insider) |

★ = primary research contribution, measured against BlockFECS.

---

## 3. Users, roles and organisations

### 3.1 Organisations (Fabric orgs)
| Org | MSP ID | Who | Ledger role |
|---|---|---|---|
| Police | `PoliceMSP` | Field officers, investigators, supervisors/custodians | Registers evidence, initiates transfers, owns cases |
| FSL (Forensic Science Laboratory) | `FSLMSP` | Forensic analysts, FSL supervisors | Receives evidence, records examinations, issues expert certificates (BSA §63 Part B) |
| Court | `CourtMSP` | Court clerks, prosecution/legal reviewers | Receives dossiers, verifies, acknowledges receipt |
| Orderer | `OrdererMSP` | Infrastructure | Raft ordering service |

A **public verifier** (judge, defence counsel, anyone with a QR) is *not* a network member. They use the read-only portal (§15.4), which exposes only non-sensitive verification data.

### 3.2 Application roles
| Role code | Typical org | Core permissions | Explicitly NOT allowed |
|---|---|---|---|
| `FIELD_OFFICER` | Police | Capture/upload into assigned cases & tasks; view own captures & assigned tasks; acknowledge custody received | Browse other cases; export; approve |
| `INVESTIGATOR` (case lead) | Police | Create/manage cases; assign members & tasks; view case evidence; review correlation suggestions; run analysis; request transfers/exports; use copilot; generate dossier drafts | Approve own requests; change roles |
| `FORENSIC_ANALYST` | FSL | View evidence transferred to FSL; verify hashes; run content analysis; create derivatives; record examination; fill §63 Part B | Register original field evidence on behalf of police; export outside FSL without approval |
| `SUPERVISOR` (evidence custodian) | Police / FSL | Approve transfers, exports, restricted releases, dispositions; set legal hold; manage case membership; receive insider-threat & integrity alerts; review audit | Approve a request they themselves created (two-person rule) |
| `LEGAL_REVIEWER` | Court | View dossiers & evidence shared to Court; verify; acknowledge receipt; legal-reference assistant | Modify evidence; run analysis |
| `SYSTEM_ADMIN` | Any | Manage users, devices, org config, system health | **Read evidence content** (separation of duties). Admin actions are audited like any other. |

Case-level membership is required in addition to role: a user acts on evidence only if they are a member of that case (or the evidence was transferred to their org and shared with them). Evidence has a **sensitivity label**: `NORMAL`, `RESTRICTED` (download/export needs approval), `SEALED` (view needs approval; e.g. victim identity, minors).

### 3.3 Personas (use these names in seed data and demos — all fictional)
- **SI Ravi Kumar** — Field officer, Police. Captures at scenes with patchy 4G.
- **Inspector Meera Rao** — Investigator/case lead, Police.
- **Arjun Shetty** — Forensic analyst, FSL Mysuru.
- **DSP Kavya Nair** — Supervisor/evidence custodian, Police.
- **Priya Menon** — Legal reviewer, Court.
- **Admin Suresh** — System admin.

### 3.4 Top user journeys (demo backbone)
1. Ravi captures 2 photos + a video at a hit-and-run scene in airplane mode → reconnects → items sync once, signed, hashed, registered.
2. Meera opens the case, sees items on the map and timeline, gets correlation suggestions with reasons, confirms/rejects them, sees the graph form an incident sequence.
3. Meera requests transfer of the CCTV clip to FSL → Kavya approves → Arjun receives, verifies hash, runs OCR/plate detection → derivative created with lineage.
4. Meera generates the §63 dossier; compliance checker warns “Search & seizure recording missing (BNSS §105)”; she fixes it; final dossier is signed with QR codes.
5. Priya (Court) scans a QR, drops the file into the portal → browser re-hashes → ✓ matches ledger and public anchor.
6. A tampered copy is dropped → ✗ mismatch shown clearly.
7. Meera asks the copilot “What happened between 14:00 and 15:00?” → grounded answer citing evidence IDs; asks about another case she isn't on → refused.

---

## 4. Non-negotiable principles (MUST — violating any is a bug)

1. **No evidence payloads on any blockchain.** Ledger holds identifiers, SHA-256 hashes, CIDs, minimal metadata, events, approvals, references.
2. **Minimum sensitive data on-chain.** Precise GPS, personal identifiers of suspects/victims, free-text notes → Private Data Collections or off-chain DB, never public world state. Immutable ≠ deletable; design for privacy upfront.
3. **Originals are never modified.** Every transform (crop, redact, transcode, keyframe, OCR text, transcript) creates a **new derivative** with its own hash and a `DERIVED_FROM` link + provenance record.
4. **Append-only history.** Mistakes are corrected with a new `CORRECTION` event that references the original; no UPDATE/DELETE of custody or audit records (enforce with DB permissions/triggers too).
5. **Authorization at the service layer**, never only in UI. Every API handler goes through the policy module; negative tests exist for every sensitive endpoint.
6. **Two keys to the vault:** reading content requires both access authorization **and** policy-checked key release. Revocation blocks future access but cannot erase already-downloaded plaintext — state this honestly in UI and report.
7. **No secrets or key material in logs**, ever. Log key-release *decisions*, not keys. Redact tokens, passwords, OTPs, DEKs, file contents.
8. **AI outputs are leads.** Use “suggested”, “flagged for review”, never “proven”, “fake”, “guilty”. Show model name/version, inputs, confidence, reasons, limitations.
9. **Visual distinction of truth levels everywhere:** *Observed fact* (ledger/metadata) vs *Algorithmic suggestion* vs *Human-confirmed* — distinct style tokens (§19.4).
10. **Timestamps carry their source and uncertainty** (`DEVICE`, `SERVER`, `TSA`, `LEDGER`, `EXIF`, `MANUAL`). Device time and GPS are claims, not proof.
11. **Missing data is shown, not inferred.** Gaps in custody, missing GPS, missing approvals are flagged, never silently filled.
12. **Copilot is read-only and permission-scoped.** Evidence content is untrusted input; text inside evidence can never trigger actions. Consequential actions require explicit human confirmation in the UI.
13. **Legal citations are versioned and sourced** from official texts; the system never decides admissibility.
14. **Idempotency everywhere** a client may retry (sync, uploads, ledger submissions).
15. **Availability ≠ integrity.** Storage outage, missing object and hash mismatch are three different states with different alerts; a failed hash is escalated, never overwritten.
16. **Everything reproducible:** analysis records tool/model version, config hash, input hash, output hash, timings.

---

## 5. Technology stack and key decisions

### 5.1 Stack summary

| Layer | Choice | Why |
|---|---|---|
| **Mobile field app** | **Flutter (stable channel, Dart 3.x)** — Android (primary), iOS (secondary). No Flutter web build. | Offline-first capture, hardware-backed signing via platform channels, encrypted local DB, background sync, camera/audio/GPS: Flutter's strongest ground. Scope: field officers first, plus a lightweight on-the-go view for investigators/supervisors (cases, evidence detail, custody accept, approvals, alerts, tasks, copilot). |
| **Web investigator workspace** | **React 19 + TypeScript (strict) + Vite**, single-page app | As specified in the synopsis/PPT. Best ecosystem for data-dense desktop work: graph (Cytoscape.js), maps (react-leaflet), virtualised tables, PDF/video viewers, keyboard-driven review. Shares TypeScript and zod schemas with the API. |
| Web libraries | TanStack Router (type-safe, file-based routes) · TanStack Query (server state) · Zustand (UI-only state) · Tailwind CSS v4 themed from design tokens · Radix UI primitives (shadcn/ui-style source components, fully re-skinned) · Motion (animations) · Cytoscape.js + fcose layout · react-leaflet · TanStack Table + TanStack Virtual · react-hook-form + zod · react-pdf · hash-wasm in a Web Worker · Storybook (design-system gallery) | Details and rules in §19.10. |
| Public verify portal | **Vite + TypeScript (no framework or Preact) static site** | Must load instantly on a phone in a courtroom from a QR scan; no login; tiny bundle; hashes file locally with `hash-wasm`. |
| Core API | **Node.js 24 LTS (ADR-002) + NestJS (TypeScript strict)**, Fastify adapter | Synopsis specifies Node.js; official Fabric Gateway SDK (`@hyperledger/fabric-gateway`) is first-class in Node; NestJS modules/guards give clean boundaries for RBAC. |
| Validation / contracts | `zod` (+ `nestjs-zod`) → OpenAPI 3.1 → generated **Dart client** for mobile (`openapi-generator` dart-dio) and **TypeScript client + TanStack Query hooks** for web (`orval`) | One schema source; no hand-written DTO drift between either client and the API. |
| ORM / DB | **PostgreSQL 16** + **PostGIS** (geo) + **pgvector** (embeddings) via **Prisma** | One relational store for app state, geospatial queries and RAG vectors. |
| Queue / events | **Redis 7** — BullMQ for Node-internal jobs; **Redis Streams** (consumer groups) for Node ⇄ Python job dispatch | Simple, cross-language, idempotent consumers. |
| Uploads | **tus** resumable upload protocol (`@tus/server` on API; `tus_client` in Dart; `tus-js-client` on web) | Large videos over flaky networks; resume after app restart. |
| Permissioned ledger | **Hyperledger Fabric v2.5 LTS** (3 orgs + Raft orderer), **Go chaincode** (`fabric-contract-api-go`) | Synopsis/PPT requirement. v2.5 LTS is best documented; v3.x MAY be used via ADR after verifying samples work. |
| Public anchoring | **Solidity** anchor contract on **Polygon Amoy testnet** via **ethers v6**; contract built/tested with **Foundry** (or Hardhat). Fallback provider: **OpenTimestamps** | External, low-cost, verifiable by outsiders. Pluggable `AnchorPort`. |
| Off-chain storage | **Private IPFS** (Kubo nodes + IPFS Cluster, private swarm key) as primary; **MinIO (S3)** as independent replica (arm64 image choice: ADR-003) | Synopsis requires IPFS; replica enables resilience/recovery demo. Pluggable `StoragePort`. |
| Key management | **HashiCorp Vault** (Transit engine) for KEKs, envelope encryption (per-file DEK, AES-256-GCM) — or OpenBao (API-compatible) | Real key-release policy, rotation, audit; dev mode in Docker. |
| Trusted timestamps | **RFC 3161 TSA** client (FreeTSA in dev; self-hosted OpenSSL TSA container as fallback) | Proves hash existed at time T independent of device clock. |
| AI services | **Python 3.12 + FastAPI**, managed with **uv**; workers consume Redis Streams | Ecosystem for OCR/STT/vision/ML. |
| ML | XGBoost, scikit-learn (calibration, IsolationForest), SHAP, pandas, numpy | Synopsis requirement. |
| Content | Tesseract 5 (eng+hin+kan) and/or PaddleOCR; faster-whisper; Ultralytics YOLO (+ licence-plate model) `[VERIFY licence: AGPL — fine for academic use]`; imagehash (pHash); ffmpeg (keyframes, scene detection); exiftool; ELA via Pillow | Synopsis/PPT. |
| Graph | **Neo4j 5 Community**; community detection via NetworkX/igraph Louvain in Python (write-back), or Neo4j GDS if available | Synopsis requirement. |
| Embeddings | `bge-m3` (multilingual — English/Hindi/Kannada) via sentence-transformers, served by AI service | Local, private, multilingual. |
| LLM | Provider-agnostic `LLMPort`: **local Ollama** (default, privacy) and **Anthropic Claude API** (optional, `claude-sonnet-5-5`) behind `ALLOW_EXTERNAL_LLM` flag with redaction | Evidence must not leak to third parties by default. |
| PDF dossier | Typst (or WeasyPrint) template rendering in AI/doc service; **pyHanko** for PAdES signature | Beautiful typeset output + real PDF signatures. |
| Observability | pino (Node) / structlog (Python) JSON logs with redaction; OpenTelemetry traces (optional); Prometheus + Grafana (optional, Phase 4) | |
| Benchmarking | **Hyperledger Caliper** for ledger latency/throughput; pytest-benchmark / k6 for API | Matches base paper metrics. |
| Containers | Docker Compose (dev), profiles per subsystem | Whole stack reproducible on one laptop (16 GB RAM target; heavy models optional). |

### 5.2 Decision record: two clients — Flutter mobile, React web (ADR-001)
The synopsis/PPT specify **React (web) + Flutter (mobile)**, and this spec follows that. Each client is used where it is strongest: Flutter for the offline, sensor- and hardware-key-heavy field app, React for the information-dense investigator workspace (graphs, maps, tables, dossier building, audit).

Costs of two UI codebases, and how we contain them:
- **One visual language**: `packages/design-tokens/tokens.json` is the single source → generated Dart (`LvTokens`), CSS custom properties and the Tailwind theme. Signature components (§19.3) have one written spec and two implementations; parity is checked with Flutter golden tests and Playwright screenshot tests.
- **One API contract**: both clients are generated from the same OpenAPI file; no hand-written DTOs anywhere.
- **One crypto behaviour**: SHA-256 streaming, RFC 8785 JCS, Merkle proof verification and QR token parsing exist as `packages/lv-crypto-ts` (used by web + verify portal) and `apps/mobile/lib/core/crypto` (Dart). Both MUST pass the same shared test-vector files in `packages/contracts/test-vectors/`.
- **Explicit feature split** (§19.5): capture and device signing only on mobile; heavy analysis views (graph, correlation review queue, dossier builder, audit explorer, storage health, admin, legal reader) only on web; shared views (cases, evidence detail, custody, approvals, alerts, tasks, map, copilot) on both, built web-first.
- Web uploads have no hardware key: they are `source=WEB_UPLOAD`, server-attested, with a distinct provenance badge.

### 5.3 Ports & adapters (hexagonal) — external systems MUST be behind interfaces
`LedgerPort` (FabricLedger, MockLedger) · `StoragePort` (IpfsStorage, S3Storage, LocalFsStorage) · `KeyPort` (VaultKeys, LocalDevKeys) · `AnchorPort` (PolygonAnchor, OpenTimestampsAnchor, NoopAnchor) · `TsaPort` (Rfc3161Tsa, NoopTsa) · `LLMPort` (Ollama, Anthropic) · `GraphPort` (Neo4jGraph). The **MockLedger** (Postgres hash-chained table emulating chaincode semantics, *same validation rules*) lets developers work without Fabric running, but every acceptance test for Phase 1+ MUST also pass against real Fabric in CI/demo.

---

## 6. Architecture

### 6.1 Four layers (matches synopsis Figure 1)
```mermaid
flowchart TB
  subgraph L1[Layer 1 · Capture — mobile & web]
    FA[Flutter field app<br/>hash + sign on device<br/>encrypted offline queue]
    WU[React web workspace<br/>upload · investigate]
  end
  subgraph L2[Layer 2 · Trust ledger & storage]
    API[NestJS API<br/>auth · RBAC · approvals · audit]
    FAB[(Hyperledger Fabric<br/>Police · FSL · Court peers<br/>Go chaincode)]
    IPFS[(Private IPFS cluster<br/>AES-256-GCM objects)]
    S3[(MinIO replica)]
    V[Vault KEKs]
    PUB[(Polygon Amoy<br/>hourly Merkle anchor)]
    PG[(PostgreSQL + PostGIS + pgvector)]
  end
  subgraph L3[Layer 3 · AI services — off-chain Python]
    CI[Content intelligence<br/>OCR · Whisper · YOLO · pHash · ELA]
    CO[Learned correlation<br/>XGBoost · SHAP · active learning]
    GR[(Neo4j evidence graph)]
    LR[Legal RAG<br/>BNS · BNSS · BSA]
    CP[Copilot orchestrator]
    AN[Anomaly / insider threat]
  end
  subgraph L4[Layer 4 · Outputs]
    WS[Investigator workspace<br/>dashboard · map · graph · timeline]
    DO[§63 dossier + manifest + QR]
    VP[Public verify portal]
  end
  FA -->|tus upload + signed manifest| API
  WU --> API
  API --> FAB
  API --> IPFS
  API --> S3
  API --> V
  API --> PG
  API -->|Redis Streams jobs| CI & CO & LR & CP & AN
  CO --> GR
  API -->|anchor job| PUB
  API --> WS & DO
  VP -->|public read-only API| API
```

### 6.2 Service boundaries
- **API (NestJS)** is the **only** component reachable by clients. It owns authN/authZ, case & evidence state, the ledger gateway, storage, keys, audit, and orchestration.
- **AI service (FastAPI)** is internal-only (private network). It trusts nothing from clients; every request from the API carries a **signed scope token** (JWT, `aud=ai-service`, `sub=userId`, `cases=[...]`, `exp≤5 min`, Ed25519) and every query it runs filters by those case IDs. It reads evidence **only via short-lived signed URLs** from the API that stream decrypted bytes into a temp dir which is wiped after the job.
- **Neo4j** is written only by AI service; read by AI service (graph queries are proxied through API endpoints).
- **Verify portal** talks only to `/public/v1/*` endpoints (rate limited, no auth, minimal data).

### 6.3 Key flows

**F1 — Secure capture → registration**
```mermaid
sequenceDiagram
  participant App as Flutter mobile app (device)
  participant API
  participant TSA
  participant Store as IPFS + replica
  participant Vault
  participant Ledger as Fabric
  App->>App: capture bytes → SHA-256 (streaming) → build capture manifest (JCS)
  App->>App: sign manifest with hardware key (ECDSA P-256)
  App->>App: encrypt file into local queue (AES-GCM, key in secure storage)
  Note over App: state = QUEUED (works offline)
  App->>API: POST /captures (manifest + signature + captureId) [idempotent]
  API-->>App: uploadUrl (tus) or 200 already-registered
  App->>API: tus PATCH chunks (resumable)
  API->>API: re-hash plaintext stream; compare with manifest hash; verify signature vs device key on ledger
  alt mismatch or bad signature
    API->>API: reject, audit CAPTURE_REJECTED, keep quarantine copy
  else ok
    API->>TSA: RFC 3161 request(hash)
    API->>Vault: generate DEK (wrapped by case KEK)
    API->>API: encrypt → LVENC1 ciphertext
    API->>Store: put ciphertext → CID; replicate to MinIO
    API->>Store: read back → decrypt → re-hash (verify-after-write)
    API->>Ledger: RegisterEvidence(evidenceId, sha256, cid, meta, deviceSig, tsaToken hash) 
    Ledger-->>API: txId, block
    API-->>App: REGISTERED {evidenceId, txId}
  end
```

**F2 — Custody transfer with two-person approval (Phase 3 full; Phase 1 single-step)**
Request (Meera) → `ApprovalContract.CreateRequest` → Approve (Kavya ≠ Meera, role SUPERVISOR) → threshold met → `CustodyContract.InitiateTransfer(evidenceId, toOrg/toUser, approvalId)` → recipient `AcceptTransfer` (acknowledgement) → custody holder changes. Each step = ledger event.

**F3 — Retrieval & verification**
User requests view → policy check → key release check (sensitivity, approvals) → Vault unwraps DEK → stream-decrypt from primary (fallback replica) → hash on the fly → if hash ≠ registered: block content, raise `INTEGRITY_MISMATCH` alert, record `IntegrityCheck(FAILED)` → else serve with viewer watermark (for previews) and record `ACCESS` audit.

**F4 — Analysis pipeline**
`evidence.registered` stream event → AI worker fetches via signed URL → content extraction → derivatives (each hashed, stored, registered via API `POST /internal/derivatives`) → features → candidate retrieval → correlation scoring → suggestions + graph update → `analysis.completed` event → WebSocket notify.

**F5 — Public QR verification** — see §15.4.

**F6 — Copilot query** — see §16.

---

## 7. Repository layout (monorepo)

```
lawvault/
├─ CLAUDE.md
├─ README.md
├─ Makefile                      # one-word entrypoints: make up, make test, make fabric-up, make seed, make demo
├─ docs/
│  ├─ lawvault_specs.md          # THIS FILE
│  ├─ PROGRESS.md                # living milestone checklist (updated every session)
│  ├─ adr/                       # 000-template.md, 001-react-web-flutter-mobile.md, ...
│  ├─ api/openapi.yaml           # generated, committed
│  ├─ diagrams/                  # mermaid sources
│  ├─ evaluation/                # experiment reports (markdown + figures)
│  └─ legal/                     # source registry for statutes, versions, checksums
├─ apps/
│  ├─ mobile/                    # Flutter field app: android (primary), ios
│  │  ├─ lib/
│  │  │  ├─ app/                 # bootstrap, router, theme, l10n, di
│  │  │  ├─ core/                # design_system/, crypto/, network/, storage/, utils/
│  │  │  ├─ features/<feature>/{data,domain,presentation}/
│  │  │  └─ main_{dev,prod}.dart
│  │  ├─ android/app/src/main/kotlin/.../SecureCapturePlugin.kt   # Keystore signing + attestation
│  │  ├─ ios/Runner/SecureCapture.swift                           # Secure Enclave signing
│  │  ├─ assets/fonts/ assets/icons/ assets/illustrations/
│  │  └─ test/ integration_test/
│  ├─ web/                       # React 19 + TS + Vite investigator workspace
│  │  ├─ src/
│  │  │  ├─ app/                 # providers, router (TanStack Router), query client, auth bootstrap
│  │  │  ├─ routes/              # file-based routes: /login, /cases/$caseId/{overview,evidence,timeline,map,graph,...}
│  │  │  ├─ components/ds/       # design-system components (HashGlyph, IntegritySeal, CustodyChain, ...)
│  │  │  ├─ components/ui/       # re-skinned Radix/shadcn primitives (button, dialog, tabs, table, ...)
│  │  │  ├─ features/<feature>/  # api hooks, components, state, utils per feature
│  │  │  ├─ lib/                 # api client (generated), auth, ws, workers/hash.worker.ts, format, i18n
│  │  │  └─ styles/              # tokens.css (generated), globals.css
│  │  ├─ .storybook/  stories/   # design-system gallery
│  │  └─ tests/ (vitest unit, playwright e2e + screenshots)
│  ├─ api/                       # NestJS
│  │  ├─ src/
│  │  │  ├─ main.ts app.module.ts
│  │  │  ├─ common/              # config, logging(redaction), errors, idempotency, pagination
│  │  │  ├─ modules/
│  │  │  │  ├─ auth/ users/ orgs/ devices/ cases/ evidence/ custody/ capture-sync/
│  │  │  │  ├─ uploads/ storage/ keys/ ledger/ approvals/ audit/ alerts/ tasks/ geo/
│  │  │  │  ├─ analysis/ correlation/ graph/ legal/ dossier/ verify-public/ copilot/
│  │  │  │  ├─ resilience/ anchoring/ notifications/ admin/
│  │  │  ├─ policy/              # PolicyService + permission matrix + tests
│  │  │  └─ ports/               # LedgerPort, StoragePort, KeyPort, AnchorPort, TsaPort
│  │  ├─ prisma/schema.prisma prisma/migrations/
│  │  └─ test/ (unit, e2e with testcontainers)
│  └─ verify-portal/             # Vite + TS static site (separate tiny bundle; uses packages/lv-crypto-ts)
├─ services/
│  └─ ai/                        # FastAPI + workers
│     ├─ pyproject.toml uv.lock
│     ├─ lawvault_ai/
│     │  ├─ api/ (routers)  workers/  common/ (scope token, provenance, storage client)
│     │  ├─ content/ (ocr, stt, vision, phash, keyframes, exif, ela, deepfake)
│     │  ├─ correlation/ (features, baseline_blockfecs, model, explain, active_learning)
│     │  ├─ graph/ (schema, candidates, communities, event_chains)
│     │  ├─ legal/ (ingest, chunk, retrieve, mapping, sec63, compliance_rules/)
│     │  ├─ copilot/ (orchestrator, prompts, tools, guards)
│     │  ├─ anomaly/ (insider_threat)
│     │  └─ dossier/ (render, sign, manifest)
│     ├─ models/registry.yaml    # name, version, source URL, sha256 of weights, licence
│     └─ tests/
├─ blockchain/
│  ├─ fabric/
│  │  ├─ network/                # compose, configtx.yaml, crypto-config / fabric-ca configs, scripts
│  │  ├─ chaincode/lawvault/     # Go module: contracts/, model/, validation/, tests
│  │  └─ collections_config.json
│  └─ anchor/                    # Foundry project: src/LawVaultAnchor.sol, test/, script/
├─ packages/
│  ├─ contracts/                 # shared JSON Schemas (events, manifest, provenance, dossier-manifest) + test-vectors/
│  ├─ api-client-ts/             # orval-generated TS client + TanStack Query hooks (web, portal)
│  ├─ lv-crypto-ts/              # SHA-256 streaming, JCS, Merkle proof verify, QR token parse (web + portal)
│  └─ design-tokens/             # tokens.json → generated Dart, CSS variables, Tailwind theme (+ PDF)
├─ eval/
│  ├─ datasets/ (synthetic generator, CFReDS fetch scripts, labels)
│  ├─ harness/ (correlation, graph scale, ocr, legal retrieval, copilot, caliper configs)
│  └─ notebooks/
├─ infra/
│  ├─ docker-compose.yml         # profiles: core, fabric, ai, observability
│  ├─ vault/ ipfs/ minio/ neo4j/ postgres/ tsa/
│  └─ .env.example
└─ scripts/                      # seed, demo scenario, tamper simulation, outage simulation
```

---

## 8. Domain model

### 8.1 Identifiers
- Internal primary keys: **UUIDv7** (time-ordered).
- Human-readable IDs (shown in UI, dossier, ledger): `LV-CASE-2026-0001`, `LV-EV-2026-000123`, derivatives `LV-EV-2026-000123-D01`, tasks `LV-TSK-2026-0042`, approvals `LV-APR-…`, dossiers `LV-DOS-…`. Allocated by DB sequences per year; never reused.
- Client capture ID: UUIDv7 generated on device at capture time (idempotency key).
- Device ID: `LV-DEV-<first 12 hex of SHA-256(device public key)>`.

### 8.2 Core entities (PostgreSQL; ★ = mirrored on ledger)
| Entity | Key fields |
|---|---|
| `Org` | id, code (POLICE/FSL/COURT), mspId, name |
| `User` | id, orgId, name, email, phone, passwordHash (argon2id), mfaSecretEnc, roles[], status (ACTIVE/SUSPENDED/REVOKED), lastLoginAt |
| `Session` | id, userId, refreshTokenHash, deviceInfo, ip, createdAt, expiresAt, revokedAt |
| `Device` ★ | id, userId, platform, model, publicKeyPem, attestationChain, keyAlgo, securityLevel (STRONGBOX/TEE/SECURE_ENCLAVE/SOFTWARE), status, registeredTxId |
| `Case` | id, code, title, description, firNumber?, policeStation, offenceSections[] (BNS refs), status (OPEN/UNDER_INVESTIGATION/CHARGESHEETED/CLOSED/ARCHIVED), leadUserId, sensitivity, createdAt |
| `CaseMember` | caseId, userId, caseRole (LEAD/MEMBER/ANALYST/REVIEWER), addedBy, addedAt, removedAt |
| `Evidence` ★ | id, code, caseId, parentId? (derivatives), kind (ORIGINAL/DERIVATIVE), mediaType (IMAGE/VIDEO/AUDIO/DOCUMENT/LOG/IOT/OTHER), mimeType, sizeBytes, sha256, originalFilename, sensitivity, status (see 8.4), currentHolderUserId, currentHolderOrg, legalHold (bool), source (DEVICE_SIGNED/WEB_UPLOAD/DERIVED/IMPORTED), captureId?, deviceId?, title, description |
| `EvidenceMetadata` | evidenceId, capturedAt{value,source,uncertaintySec}, receivedAt, location{lat,lon,accuracyM,source: GPS/NETWORK/MANUAL/EXIF/NONE}, exif json, deviceClockOffsetSec, userNotes, missingFields[] |
| `StorageObject` | id, evidenceId, backend (IPFS/S3/LOCAL), locator (CID / bucket key), ciphertextSha256, encFormat (LVENC1), dekWrapped, kekId/version, isPrimary, lastVerifiedAt, state (HEALTHY/UNAVAILABLE/MISSING/CORRUPT) |
| `CustodyEvent` ★ | id, evidenceId, type (8.5), fromUser/org, toUser/org, actorUserId, reason, approvalId?, correctsEventId?, occurredAt, ledgerTxId, blockNumber |
| `IntegrityCheck` ★(summary) | id, evidenceId, storageObjectId, trigger (ON_ACCESS/SCHEDULED/MANUAL/RECOVERY), result (PASS/FAIL/UNAVAILABLE), computedSha256, durationMs, checkedAt |
| `ApprovalRequest` ★ | id, action (EXTERNAL_TRANSFER/BULK_EXPORT/RESTRICTED_RELEASE/SEALED_VIEW/DISPOSITION/LEGAL_HOLD_RELEASE/KEY_RECOVERY), targetIds[], requesterId, justification, requiredApprovals (default 1 approver ≠ requester; configurable 2), status (PENDING/APPROVED/REJECTED/EXPIRED/CANCELLED/EXECUTED), expiresAt |
| `ApprovalDecision` ★ | requestId, approverId, decision, comment, decidedAt, ledgerTxId |
| `AuditEvent` | id, seq, actorUserId, actorOrg, action, resourceType, resourceId, caseId, result (ALLOW/DENY/ERROR), reason, ip, userAgent, requestId, at, prevHash, eventHash, batchId |
| `AuditBatch` ★ | id, fromSeq, toSeq, merkleRoot, ledgerTxId, createdAt |
| `CaptureRecord` (sync) | captureId (unique with deviceId), deviceId, userId, caseId, taskId?, manifestJson, signature, clientState, serverState (RECEIVED/UPLOADING/VERIFYING/REGISTERED/REJECTED/CONFLICT), rejectReason, evidenceId? |
| `TsaToken` | evidenceId, tsaName, tokenDer, genTime, hashAlgo, verified |
| `Task` | id, code, caseId, title, type (COLLECT_CCTV/COLLECT_PHONE/COLLECT_DOCUMENT/SEARCH_SEIZURE/SCENE_VISIT/INTERVIEW_RECORDING/OTHER), location (point + radius), assigneeId, dueAt, status (OPEN/ASSIGNED/IN_PROGRESS/COMPLETED/BLOCKED/CANCELLED), linkedEvidenceIds[] |
| `AnalysisJob` | id, evidenceId(s), pipeline, status, requestedBy, attempts, error |
| `AnalysisRun` (provenance) | id, jobId, tool, toolVersion, modelName, modelVersion, modelWeightsSha256, configJson, configSha256, inputSha256[], outputSha256[], startedAt, finishedAt, host, status, warnings[] |
| `ExtractedContent` | id, evidenceId, derivativeId?, kind (OCR_TEXT/TRANSCRIPT/OBJECTS/PLATES/KEYFRAMES/EXIF/DOC_META/ENTITIES), language, contentJson/text, confidence, analysisRunId |
| `Embedding` | id, caseId, sourceType, sourceId, chunkIndex, text, vector (pgvector 1024), model |
| `CorrelationSuggestion` | id, caseId, evidenceA, evidenceB, predictedClass (DUPLICATE/RELATED/SUPPLEMENTARY/UNRELATED), probabilities{...}, engine (BASELINE/LEARNED), modelVersion, topReasons[] (SHAP), missingSignals[], status (SUGGESTED/CONFIRMED/REJECTED/INCONCLUSIVE), reviewedBy, reviewedAt, reviewNote |
| `Anomaly` | id, evidenceId?, userId?, kind (ELA_SUSPECT/METADATA_INCONSISTENT/DEEPFAKE_SUSPECT/FORMAT_CHANGE/LOCATION_TIME_CONFLICT/INSIDER_ACCESS), score, details, modelVersion, status (OPEN/DISMISSED/ESCALATED/CONFIRMED) |
| `Alert` | id, severity (INFO/WARN/HIGH/CRITICAL), kind, caseId?, evidenceId?, message, recipients, ackBy, ackAt |
| `LegalSource` | id, act (BNS/BNSS/BSA/IPC/CrPC/IEA), version/date, sourceUrl, fileSha256, ingestedAt |
| `LegalSection` | id, sourceId, number, title, text, chapter, embeddingIds |
| `SectionMapping` | oldAct, oldSection, newAct, newSection, note, source |
| `Dossier` ★ | id, code, caseId, scopeEvidenceIds[], status (DRAFT/FINAL/SUPERSEDED), pdfSha256, manifestSha256, signedBy, signatureAlgo, generatorVersion, warnings[], ledgerTxId |
| `Sec63Certificate` | id, dossierId, evidenceId, partA json, partB json?, status |
| `Anchor` ★ | id, batchFrom, batchTo, merkleRoot, network (POLYGON_AMOY/OTS), txHash, blockNumber, anchoredAt, status |
| `ReplicaHealth` | storageObjectId, lastCheckAt, lastSuccessAt, consecutiveFailures, state |

### 8.3 Timestamp semantics (MUST)
Every displayed time uses a `TimeClaim { value: ISO-8601 with offset, source: DEVICE|SERVER|TSA|LEDGER|EXIF|MANUAL|EXTERNAL, uncertaintySec?: number, note? }`. Store UTC, display in **Asia/Kolkata** by default (user-switchable). Device clock offset is estimated at each sync (`serverTime − deviceTime` midpoint) and stored, but the original device claim is never overwritten.

### 8.4 Evidence lifecycle state machine
```
                ┌──────────── CORRECTION events may annotate any state ────────────┐
CAPTURED(local) → QUEUED(local) → RECEIVED → VERIFYING → REGISTERED → IN_CUSTODY
                                       ↘ REJECTED (hash/signature mismatch, policy)
IN_CUSTODY ⇄ TRANSFER_PENDING → IN_CUSTODY(new holder)
IN_CUSTODY → UNDER_EXAMINATION (FSL) → IN_CUSTODY
IN_CUSTODY → SUBMITTED_TO_COURT
any registered state + legalHold=true blocks DISPOSED
IN_CUSTODY → DISPOSAL_PENDING (approval) → DISPOSED (ledger record kept forever; off-chain ciphertext crypto-shredded by destroying DEK)
Integrity flags (orthogonal): VERIFIED | UNVERIFIED | MISMATCH | UNAVAILABLE
```

### 8.5 Custody / ledger event types
`REGISTERED`, `DERIVATIVE_REGISTERED`, `TRANSFER_INITIATED`, `TRANSFER_ACCEPTED`, `TRANSFER_REJECTED`, `TRANSFER_CANCELLED`, `EXAMINATION_STARTED`, `EXAMINATION_COMPLETED`, `ACCESSED` (batched via audit anchoring for views; direct for downloads/exports), `EXPORTED`, `INTEGRITY_VERIFIED`, `INTEGRITY_FAILED`, `RECOVERED_FROM_REPLICA`, `LEGAL_HOLD_SET`, `LEGAL_HOLD_RELEASED`, `SUBMITTED_TO_COURT`, `COURT_ACKNOWLEDGED`, `DISPOSAL_APPROVED`, `DISPOSED`, `CORRECTION`, `SENSITIVITY_CHANGED`.

### 8.6 Other state machines
- **Capture (client):** `CAPTURED → HASHED → SIGNED → QUEUED → UPLOADING(progress) → UPLOADED → VERIFIED → REGISTERED` · failures: `FAILED_RETRYABLE` (auto-retry with exponential backoff + jitter, cap 30 min), `FAILED_PERMANENT` (needs user action, never auto-deleted), `CONFLICT` (e.g. case closed / task reassigned — user chooses another case; original manifest preserved, reassignment logged).
- **Approval:** `PENDING → APPROVED → EXECUTED` | `REJECTED` | `EXPIRED` (default 72 h) | `CANCELLED` (by requester).
- **Suggestion review:** `SUGGESTED → CONFIRMED | REJECTED | INCONCLUSIVE` (re-reviewable; history kept).
- **Task:** `OPEN → ASSIGNED → IN_PROGRESS → COMPLETED` | `BLOCKED` | `CANCELLED`.

---

## 9. Blockchain layer (Hyperledger Fabric)

### 9.1 Network topology
- Orgs: `PoliceMSP`, `FSLMSP`, `CourtMSP` — **one peer each** in dev (two for Police MAY be added for demo), each with its own **Fabric CA**.
- Ordering: `OrdererMSP`, **Raft** with 1 orderer (dev) / 3 orderers (demo, optional).
- Channel: `evidence-channel` (all three orgs).
- Chaincode: `lawvault` (Go), Fabric **chaincode lifecycle**; initial endorsement policy `MAJORITY Endorsement`, plus **state-based endorsement (SBE)** on individual evidence keys (below).
- State DB: **CouchDB** (enables rich queries for history/indexes; add `META-INF/statedb/couchdb/indexes`).
- Start from `fabric-samples/test-network` patterns, extended to 3 orgs (`addOrg3` script logic) — script everything in `blockchain/fabric/network/` (`network.sh up|down|deployCC|reset`).

### 9.2 Identities
- Each org runs an app client identity (`police-app`, `fsl-app`, `court-app`) enrolled through its CA; the API holds one **Gateway connection per org** and submits as the org of the acting user.
- Chaincode enforces **org-level** rules via `ctx.GetClientIdentity().GetMSPID()`; the API enforces **user-level** rules and passes `actorUserId`, `actorRole`.
- Honest trade-off (document in report): user-level non-repudiation relies on the API. Stretch (MAY): per-user Fabric identities enrolled via Fabric CA with role attributes (`hf.Affiliation`, custom attrs `lv.role`) so chaincode checks `GetAttributeValue("lv.role")`.

### 9.3 On-chain vs off-chain
| Data | Where |
|---|---|
| evidenceId, caseCode, sha256, ciphertext CID(s), mediaType, mimeType, sizeBytes, kind, parentId, source, deviceId, device signature validity, TSA token hash, collectorId (pseudonymous user ID), registeredAt, currentHolderOrg, legalHold, status | **Public world state** (channel) |
| Precise GPS, user notes, suspect/victim identifiers, offence details | **PDC** `pdcPoliceFSL` (Police + FSL members; `blockToLive: 0`; `memberOnlyRead: true`); hash of private data is on chain automatically |
| Police-only operational notes | **PDC** `pdcPolice` |
| Custody events, approvals, legal hold, dossier registration, device registry, anchor records, audit batch roots | Public world state (event history via `GetHistoryForKey` + explicit event keys) |
| Files, extracted text, embeddings, model outputs, PII | **Off-chain only** |

### 9.4 World-state key design (composite keys)
```
EVIDENCE~{evidenceId}                       → EvidenceAsset
CUSTODY~{evidenceId}~{seq:010d}             → CustodyEventAsset   (append-only, seq increments)
APPROVAL~{approvalId}                       → ApprovalAsset
DEVICE~{deviceId}                           → DeviceAsset
DOSSIER~{dossierId}                         → DossierAsset
ANCHOR~{anchorId}                           → AnchorAsset
AUDITBATCH~{batchId}                        → AuditBatchAsset
IDX_CASE~{caseCode}~{evidenceId}            → 0x00   (index)
IDX_HASH~{sha256}~{evidenceId}              → 0x00   (duplicate detection / public verify)
```

### 9.5 Chaincode contracts and functions (Go)
All functions: validate inputs strictly (formats, enums, lengths), check MSP, check state transitions, emit a chaincode event `lv.<EventType>` with a compact JSON payload, return the stored asset. Use deterministic time from `ctx.GetStub().GetTxTimestamp()` — never `time.Now()`. All JSON marshalled deterministically (sorted keys).

**EvidenceContract**
- `RegisterEvidence(evidenceJSON)` — MSP must be `PoliceMSP` (originals) or `FSLMSP` (lab-originated imports). Rejects duplicate `evidenceId`. If `IDX_HASH` exists for the same case → still registers but flags `duplicateOf` (duplicates are valid evidence occurrences, must be visible). Sets SBE on the key: holder org.
- `RegisterDerivative(derivativeJSON)` — requires existing parent; MSP of current holder org; records `transform`, `analysisRunId`, `parentSha256`.
- `GetEvidence(evidenceId)`, `GetEvidenceHistory(evidenceId)` (assets + all CUSTODY events), `QueryByCase(caseCode, pageSize, bookmark)`, `FindByHash(sha256)`.
- `RecordIntegrityCheck(evidenceId, result, computedSha256, checkedAt)` — FAIL also emits `lv.IntegrityFailed`.
- `SetSensitivity(evidenceId, label, approvalId?)`.

**CustodyContract**
- `InitiateTransfer(evidenceId, toOrg, toUserId, reason, approvalId?)` — caller org must be current holder org; if `toOrg ≠ holderOrg` **and** policy requires (all cross-org transfers in Phase 3+), `approvalId` must reference an `APPROVED`, unexpired, unused approval whose targets include this evidence → marks approval `EXECUTED`. Updates SBE to require **both** holder and recipient orgs for the accept step.
- `AcceptTransfer(evidenceId, transferSeq)` — caller MSP must be `toOrg`; recipient acknowledgement; holder changes.
- `RejectTransfer`, `CancelTransfer`.
- `StartExamination / CompleteExamination(evidenceId, summaryHash, analysisRunIds[])` — `FSLMSP` only.
- `SubmitToCourt(evidenceId | dossierId)` / `AcknowledgeCourtReceipt` — `CourtMSP` for ack.
- `SetLegalHold(evidenceId, reason)` / `ReleaseLegalHold(evidenceId, approvalId)`.
- `Dispose(evidenceId, approvalId)` — fails if `legalHold`; requires approved DISPOSITION.
- `AppendCorrection(evidenceId, correctsSeq, reason)`.

**ApprovalContract**
- `CreateRequest(approvalJSON)` · `Decide(approvalId, decision, comment)` — approver's `actorUserId ≠ requesterId` (two-person rule), approver role must be `SUPERVISOR` (passed + verified by API; with per-user certs, verified by attribute) · `Cancel(approvalId)` · auto-`EXPIRED` evaluated on read/use using tx timestamp.

**DeviceRegistryContract**
- `RegisterDevice(deviceJSON)` (PoliceMSP/FSLMSP; stores public key PEM + attestation summary) · `RevokeDevice(deviceId, reason)` · `GetDevice`.

**DossierContract**
- `RegisterDossier(dossierId, caseCode, pdfSha256, manifestSha256, evidenceIds[], generatorVersion)` · `GetDossier`.

**AnchorContract / AuditContract**
- `RecordAuditBatch(batchId, fromSeq, toSeq, merkleRoot)` — app-level audit log roots (§11.6).
- `RecordAnchor(anchorId, fromBlock, toBlock, merkleRoot, network, externalTxHash)` — after public anchoring confirms.

Chaincode tests: Go unit tests with `shimtest`/mock stub for every function (happy path + each rejection rule). Target ≥ 85 % coverage of contracts.

### 9.6 Events → API
API runs a **block/chaincode event listener** per org gateway (checkpointed by block number in Postgres) that mirrors ledger events into Postgres (`CustodyEvent.ledgerTxId`, `blockNumber`) and pushes WebSocket notifications. Postgres mirror is a cache; the ledger is authoritative — a `reconcile` job compares counts/hashes nightly and alerts on divergence.

### 9.7 Ledger submission reliability
- API submits via Gateway `submitAsync` → waits commit status; timeouts and `MVCC_READ_CONFLICT` retried (max 3, jitter).
- Every submission carries an **idempotency key** (e.g. `evidenceId + eventType + seq`); chaincode rejects duplicates deterministically, so a retry after an unknown outcome is safe.
- Outbox pattern: business change + `ledger_outbox` row in one Postgres transaction → worker submits → marks done. Never “DB updated but ledger forgot”.

### 9.8 Public anchoring (external verification)
- **Batching:** every hour (configurable `ANCHOR_INTERVAL`, plus “Anchor now” admin button for demos) collect the hashes of all ledger events committed since the last anchor: leaf = `SHA-256(JCS({txId, blockNumber, eventType, evidenceId, sha256?, seq}))`.
- **Merkle tree (RFC 6962 style):** `leafHash = SHA256(0x00 || leaf)`, `node = SHA256(0x01 || left || right)`; odd node promoted unchanged. Store every leaf's **inclusion proof** (`[{sibling, position}]`).
- **Polygon Amoy contract** `LawVaultAnchor.sol`:
  ```solidity
  // SPDX-License-Identifier: MIT
  pragma solidity ^0.8.24;
  contract LawVaultAnchor {
      address public immutable owner;
      event Anchored(uint64 indexed batchId, bytes32 indexed root, uint64 fromBlock, uint64 toBlock, uint64 eventCount);
      mapping(uint64 => bytes32) public roots;
      constructor() { owner = msg.sender; }
      function anchor(uint64 batchId, bytes32 root, uint64 fromBlock, uint64 toBlock, uint64 eventCount) external {
          require(msg.sender == owner, "not owner");
          require(roots[batchId] == bytes32(0), "exists");
          roots[batchId] = root;
          emit Anchored(batchId, root, fromBlock, toBlock, eventCount);
      }
  }
  ```
  Foundry tests: only owner, no overwrite, event emitted. Deployer key from env / Vault — never committed. Faucet-funded test wallet.
- After confirmation (≥ N blocks, configurable), record on Fabric via `RecordAnchor`.
- **Fallback** `OpenTimestampsAnchor` (stamp root, upgrade later) and `NoopAnchor` (dev).
- Verify portal recomputes: file hash → ledger record → event leaf → Merkle proof → root → reads `roots[batchId]` from Amoy RPC (public) → shows ✓ with explorer link.

### 9.9 Performance targets (to measure, not promise)
Register/transfer latency p50/p95 and throughput with Caliper at 10, 100, 500, 1,000, 2,000 records; compare qualitatively with BlockFECS's reported sub-second latency, stating hardware differences.

---

## 10. Storage, cryptography and key management

### 10.1 Hashing
- **Evidence fingerprint = SHA-256 of the original plaintext bytes**, lowercase hex. Always computed streaming (64 KiB–4 MiB chunks), on device, on server after upload, and on every retrieval.
- Canonical JSON for anything hashed/signed: **RFC 8785 (JCS)**. Implementations: Dart (own small JCS encoder, mobile), TS (`canonicalize`, in `packages/lv-crypto-ts`), Go (`github.com/gowebpki/jcs` or equivalent `[VERIFY]`), Python (`rfc8785`).

### 10.2 Encryption format `LVENC1` (streaming AES-256-GCM, chunked)
```
Header (JSON, length-prefixed u32 BE):
{ "fmt":"LVENC1", "alg":"AES-256-GCM", "chunk":4194304, "kekId":"transit/keys/case-<id>", "kekVersion":3,
  "dekWrapped":"vault:v3:...", "noncePrefix":"<8 bytes b64>", "plainSha256":"<hex>", "plainSize":123 }
Body: sequence of chunks; chunk i = AES-GCM(DEK, nonce = noncePrefix(8) || u32BE(i), aad = headerHash || u32BE(i) || lastFlag) → ciphertext || 16-byte tag
```
- Last chunk sets `lastFlag=1` (prevents truncation); chunk reordering prevented by index in nonce/AAD.
- DEK: 32 random bytes per evidence object, never stored unwrapped, zeroised after use.
- **CID** is of the ciphertext (content-addressed; leaks nothing about plaintext). Ciphertext SHA-256 also recorded for replica integrity checks without decryption.

### 10.3 Envelope keys with Vault Transit
- One **KEK per case** (`transit/keys/case-<caseId>`, type `aes256-gcm96`, `exportable=false`), rotation supported (`min_decryption_version` policy).
- `datakey/wrapped` to create DEKs; `decrypt` to unwrap at access time.
- **Key release policy** (API, before calling Vault): user active & not revoked → session valid & MFA satisfied → case member (or evidence shared to their org) → sensitivity rule satisfied (RESTRICTED download/export needs approved request; SEALED view needs approved request) → evidence not DISPOSED → integrity state not MISMATCH (except for analysts investigating the mismatch). Every decision → `KEY_RELEASE` audit event (`ALLOW/DENY`, reason), no key material.
- **Crypto-shredding** on lawful disposition: delete/disable KEK version or DEK reference; ledger record kept.
- Vault itself: dev server in Docker for development; documented production notes (auto-unseal, HA) as non-goal.

### 10.4 Off-chain storage
- **Primary:** private IPFS — 2 Kubo nodes + IPFS Cluster (replication factor 2), private network (`swarm.key`, bootstrap list removed), API-only access (no public gateway).
- **Replica:** MinIO bucket `lawvault-replica`, object key `sha256/<plainSha256>/<storageObjectId>.lvenc`, versioning + object lock (governance mode) ON.
- **Write path:** encrypt → put primary → pin & cluster-replicate → put replica → **read-back verify** (ciphertext SHA-256 on both; full decrypt+rehash on primary) → only then register on ledger.
- **Read path:** primary → on failure/timeout → replica → hash verify → serve; record which backend served.
- IPFS does **not** by itself guarantee availability or confidentiality — pinning, replication, encryption and monitoring do (state in report).

### 10.5 On-device protection (Flutter mobile)
- Local DB: **drift + SQLCipher**; DB key in `flutter_secure_storage` (Android Keystore-backed / iOS Keychain `afterFirstUnlockThisDeviceOnly`).
- Queued files: encrypted with a per-file AES-GCM key wrapped by the local master key; plaintext never written to shared storage/gallery (capture directly to app sandbox; disable gallery save).
- App lock: biometric/PIN (`local_auth`) on resume after 2 min; screenshots blocked on evidence screens (Android `FLAG_SECURE`).
- Remote wipe/revoke: on next connect, revoked device → local queue preserved but locked; supervisor decides (never silently delete un-synced evidence).

---

## 11. Backend API (NestJS)

### 11.1 Conventions
- Base path `/api/v1`; JSON; **OpenAPI 3.1** generated and committed (`docs/api/openapi.yaml`); Dart client (mobile) and TS client + query hooks (web, portal) regenerated on change (`make api-client`).
- Errors: RFC 9457 Problem Details `{type, title, status, detail, instance, code, requestId}`; stable `code` strings (e.g. `EVIDENCE_HASH_MISMATCH`, `APPROVAL_REQUIRED`, `NOT_CASE_MEMBER`).
- Pagination: cursor based (`?cursor=&limit=`, max 100).
- **Idempotency:** `Idempotency-Key` header required on all POSTs that create things; stored 24 h with response.
- Request ID propagated (`X-Request-Id`) to logs, audit, AI jobs, ledger tx args.
- Time: ISO-8601 UTC with `Z` in API; client formats.
- Rate limits: auth endpoints strict; public verify endpoints per-IP.

### 11.2 Authentication
- Password (argon2id, OWASP params) + **TOTP MFA** mandatory for all roles (WebAuthn/passkeys MAY be added).
- Access token: JWT (EdDSA), 10–15 min, claims `{sub, org, roles, sid, mfa:true}`; refresh token: opaque, rotating, stored hashed, reuse detection → revoke whole session family.
- Token storage per client: **web** keeps the access token in memory and the refresh token in an `httpOnly; Secure; SameSite=Strict` cookie (CSRF token on refresh); **mobile** keeps the refresh token in `flutter_secure_storage`.
- Session table enables **immediate revocation** (every request checks `sid` not revoked via Redis cache).
- Device enrolment: logged-in officer + supervisor-issued one-time enrolment code → app generates hardware key → sends public key + attestation → API verifies attestation chain (Android Key Attestation root certs `[VERIFY current Google roots]`) → `RegisterDevice` on ledger.
- Lockout/backoff on failed logins; all auth events audited.

### 11.3 Authorization — PolicyService
Single module: `can(actor, action, resource) → {allow, reason, requires?: 'APPROVAL'|'MFA_STEP_UP'}`. Used by a global guard (coarse) **and** inside services (fine-grained, resource loaded). Permission matrix (excerpt — implement fully and test exhaustively):

| Action \ Role | FIELD_OFFICER | INVESTIGATOR | FORENSIC_ANALYST | SUPERVISOR | LEGAL_REVIEWER | SYSTEM_ADMIN |
|---|---|---|---|---|---|---|
| case.create | – | ✓ | – | ✓ | – | – |
| case.view | member | member | member/shared | member | shared | – |
| evidence.capture/upload | assigned case | member | FSL-origin only | member | – | – |
| evidence.viewMeta | own/assigned | member | shared | member | shared | – |
| evidence.viewContent (NORMAL) | own captures | member | shared | member | shared | **✗** |
| evidence.download original | – | member + reason | shared + reason | member + reason | shared | ✗ |
| RESTRICTED download/export | – | approval | approval | approval (not own req.) | approval | ✗ |
| SEALED view | – | approval | approval | approval | approval | ✗ |
| custody.initiateTransfer | – | member (cross-org needs approval) | shared (back to Police) | ✓ | – | – |
| custody.accept | recipient | recipient | recipient | recipient | recipient | – |
| approval.decide | – | – | – | ✓ (≠ requester) | – | – |
| legalHold.set/release | – | request | – | ✓ (release needs approval) | – | – |
| analysis.run | – | member | shared | member | – | – |
| correlation.review | – | member | shared | member | – | – |
| dossier.generate | – | member | – | member | – | – |
| dossier.view/verify | – | member | – | member | shared | – |
| copilot.query | – | member cases | shared cases | member cases | shared cases (legal assistant only) | – |
| users/devices.manage | – | – | – | case membership only | – | ✓ |
| audit.view | own | case | case | org | – | system (no content) |

“member” = active `CaseMember`; “shared” = evidence/dossier transferred or shared to the user's org and user assigned. Every DENY is audited (`result=DENY`) and repeated DENYs feed insider-threat features.

### 11.4 Approvals
Configurable per action (`approval_policies` table): required approver count (default 1, `EXTERNAL_TRANSFER` & `BULK_EXPORT` & `DISPOSITION` = 2 in demo config), eligible roles, expiry. Requester can never approve; the same approver can't count twice. Approval record lives on ledger (§9.5); execution checks happen in chaincode **and** API.

### 11.5 Endpoint catalogue (v1, minimum)
```
AUTH      POST /auth/login · POST /auth/mfa/verify · POST /auth/refresh · POST /auth/logout · GET /auth/me
          POST /auth/mfa/enroll · POST /devices/enroll-code (SUPERVISOR) · POST /devices/register · DELETE /devices/:id
USERS     GET/POST /admin/users · PATCH /admin/users/:id (roles, status) · POST /admin/users/:id/revoke-sessions
CASES     GET/POST /cases · GET/PATCH /cases/:id · GET/POST/DELETE /cases/:id/members
EVIDENCE  GET /cases/:id/evidence (filters: type, source, holder, integrity, time range, has-location, text)
          GET /evidence/:id · GET /evidence/:id/content (stream; Range support; watermark previews)
          POST /evidence/:id/download-request · GET /evidence/:id/history (ledger + app activity, unified)
          POST /evidence/:id/verify (on-demand integrity check) · GET /evidence/:id/derivatives · GET /evidence/:id/lineage
          POST /cases/:id/uploads (web upload init → tus URL)
CAPTURE   POST /captures (manifest; idempotent on deviceId+captureId) · GET /captures/:captureId/status
          PATCH/HEAD /uploads/tus/:uploadId (tus)
CUSTODY   POST /evidence/:id/transfers · POST /transfers/:id/accept|reject|cancel
          POST /evidence/:id/legal-hold · DELETE /evidence/:id/legal-hold · POST /evidence/:id/corrections
APPROVALS GET /approvals?mine|pending · POST /approvals · POST /approvals/:id/decide · POST /approvals/:id/cancel
AUDIT     GET /audit?case=&actor=&action=&from=&to= · GET /audit/batches/:id/verify
TIMELINE  GET /cases/:id/timeline (unified, typed, source-labelled)
TASKS     GET/POST /cases/:id/tasks · PATCH /tasks/:id · GET /me/tasks
GEO       GET /cases/:id/map (GeoJSON features: evidence points w/ provenance, tasks, incident sites)
ANALYSIS  POST /evidence/:id/analysis {pipelines[]} · GET /analysis/jobs/:id · GET /evidence/:id/extracted
CORREL.   GET /cases/:id/correlations?status=&class=&engine= · POST /correlations/:id/review {status, note}
          POST /cases/:id/correlations/recompute
GRAPH     GET /cases/:id/graph?filters (nodes/edges with provenance) · GET /cases/:id/graph/communities · GET /cases/:id/event-chains
ANOMALY   GET /cases/:id/anomalies · POST /anomalies/:id/review
LEGAL     GET /legal/search?q= · GET /legal/sections/:act/:num · GET /legal/map?old=IPC-302 · POST /cases/:id/legal/suggest
DOSSIER   POST /cases/:id/dossiers (draft) · GET /dossiers/:id · GET /dossiers/:id/compliance · POST /dossiers/:id/finalize · GET /dossiers/:id/pdf · GET /dossiers/:id/manifest
COPILOT   POST /copilot/sessions · POST /copilot/sessions/:id/messages (SSE stream) · GET /copilot/sessions/:id
ALERTS    GET /alerts · POST /alerts/:id/ack
RESIL.    GET /admin/storage/health · POST /admin/storage/check · POST /evidence/:id/recover (approval)
ANCHOR    GET /anchors · POST /admin/anchors/run
PUBLIC    GET /public/v1/verify/:token · GET /public/v1/evidence/by-hash/:sha256 · GET /public/v1/anchors/:id/proof/:leaf
INTERNAL  (AI service only, mTLS/service token) POST /internal/derivatives · POST /internal/extracted · POST /internal/suggestions
          GET /internal/evidence/:id/stream?sig=...  · POST /internal/anomalies
WS        /ws (socket.io or native WS): topics case:<id>, user:<id>, alerts
```

### 11.6 Audit log
- Every request touching a protected resource emits an `AuditEvent` (allow or deny) via an interceptor + explicit calls for domain actions.
- **Hash chain:** `eventHash = SHA256(JCS(event fields) || prevHash)`; Postgres table is **append-only** (revoke UPDATE/DELETE from app role; trigger raises on modification).
- Every 5 min or 500 events → Merkle root → `RecordAuditBatch` on Fabric; batch roots also included in public anchoring. `GET /audit/batches/:id/verify` recomputes and compares.
- Fields: actor, org, role, action, resource, case, result, reason, ip, userAgent, requestId, time. Never contents, keys or tokens.

### 11.7 Alerts
Rules (configurable): integrity FAIL (CRITICAL → supervisors + case lead), replica unavailable (WARN), ≥5 DENY in 10 min by a user (HIGH), insider-threat score above threshold (HIGH), approval pending > 24 h (INFO), custody transfer not accepted > 48 h (WARN), anchor failure (WARN), ledger/Postgres divergence (CRITICAL). Delivered in-app (WS), plus FCM push on mobile (MAY).

### 11.8 Background jobs (BullMQ in API)
`ledger-outbox`, `anchor-batch`, `audit-batch`, `integrity-scan`, `replica-health`, `approval-expiry`, `reconcile-ledger`, `insider-threat-score` (dispatches to AI), `dossier-render` (dispatches to AI/doc service).

### 11.9 Capture sync protocol (server side)
1. `POST /captures` with `{captureId, deviceId, manifest, manifestSignature, caseId, taskId?}`:
   - unknown device / revoked → 403 `DEVICE_NOT_TRUSTED`;
   - signature invalid → 422 `SIGNATURE_INVALID` (audited);
   - `(deviceId, captureId)` exists → return existing state (**idempotent**, 200);
   - case closed or user not member → 409 `CAPTURE_CONFLICT` with options;
   - else create `CaptureRecord(RECEIVED)` → 201 `{uploadUrl}`.
2. tus upload (resumable; server stores encrypted at rest in quarantine dir).
3. On finish: streaming re-hash; compare to `manifest.sha256`; mismatch → `REJECTED` + alert + keep quarantine copy for forensic review.
4. TSA timestamp over hash → encrypt → store → verify → ledger register (outbox) → `REGISTERED`.
5. Client polls `GET /captures/:id/status` or gets WS push; only on `REGISTERED` does the app mark the item synced (local encrypted copy retained for N days configurable, then wiped after server confirmation).

---

## 12. Mobile field app & Secure Capture (Flutter)

### 12.1 Capture manifest (signed object)
```json
{
  "v": 1,
  "captureId": "0192f1c2-…",            // UUIDv7
  "deviceId": "LV-DEV-3fa94c1e02ab",
  "userId": "…", "caseId": "…", "taskId": "…|null",
  "file": { "sha256": "…", "sizeBytes": 1234567, "mimeType": "image/jpeg", "originalName": "IMG_…jpg" },
  "capturedAt": { "value": "2026-12-02T14:03:11.402+05:30", "source": "DEVICE" },
  "deviceClockOffsetSec": -2.4,          // from last sync, null if unknown
  "location": { "lat": 12.30, "lon": 76.64, "accuracyM": 8.5, "source": "GPS", "fixAgeSec": 3 } ,   // or {"source":"NONE"}
  "captureMode": "IN_APP_CAMERA | IN_APP_AUDIO | IN_APP_VIDEO | IMPORTED_FILE",
  "notes": "optional, user-entered",
  "missingFields": ["location"],
  "appVersion": "1.4.0+42"
}
```
- Serialized with **JCS**, signed **ECDSA P-256 / SHA-256** by the hardware key (Android Keystore, `setIsStrongBoxBacked(true)` when available else TEE; `setUserAuthenticationRequired(false)` for capture speed but app-lock protected; iOS Secure Enclave `kSecAttrTokenIDSecureEnclave`).
- `IMPORTED_FILE` is allowed but clearly labelled (“imported — integrity provable from import time only”).
- Signing implemented in a small **platform channel plugin** (`SecureCapturePlugin`: `generateKey`, `getPublicKey`, `getAttestationChain`, `sign(bytes)`) — Kotlin + Swift, with unit tests on device/emulator.
- The React web workspace has no hardware key: web uploads are `source=WEB_UPLOAD`, server-attested (hash at server receipt), shown with a distinct provenance badge.

### 12.2 Hashing on device
Streaming SHA-256 (`package:crypto` chunked conversion, in an **isolate** to keep 60 fps UI). For in-app camera/video, hash the final file immediately after the recorder closes; show “Sealing…” micro-animation (≤ 1 s for photos).

### 12.3 Offline queue (drift tables)
`captures(captureId PK, caseId, taskId, filePathEnc, manifestJson, signatureB64, state, attempts, lastError, nextAttemptAt, createdAt, updatedAt)`, `sync_log(...)`, `cached_cases`, `cached_tasks`, `cached_legal_quickref` (optional).
- Background sync via `workmanager` (Android) / BGTaskScheduler (iOS) + on connectivity regain (`connectivity_plus`) + manual “Sync now”.
- Upload with tus client; resume offsets persisted; constraints: unmetered network optional setting for large videos.
- **Never** delete a capture that isn't `REGISTERED` on the server. `FAILED_PERMANENT` items stay visible with reason and actions (retry / reassign case / report).
- Queue survives app kill and device restart (test this).

### 12.4 Field-app feature list
- Login + MFA, biometric app lock, device enrolment wizard.
- **My Tasks** (offline-cached): list + map, task detail, navigate (external maps intent), start/complete task, capture against task.
- **Capture**: photo, video (with max duration setting), audio, document scan (edge detection, multi-page → PDF), import file; mandatory case/task selection (defaults from active task); optional note; shows GPS quality and “missing” fields honestly.
- **Queue**: per-item state with progress, hash glyph, retry, details (manifest view).
- **Case quick view**: evidence I captured, custody acknowledgements (accept incoming transfer).
- **Settings**: sync policy, language (EN/HI/KN), theme, about/scope note, device info & key security level.

---

## 13. AI services (Python, off-chain)

### 13.1 Common job contract
Redis Stream `lv.jobs` messages: `{jobId, pipeline, evidenceIds[], caseId, requestedBy, scopeToken, requestId, params}`. Consumers in group `ai-workers`; at-least-once delivery → handlers **idempotent** by `(jobId, pipeline)`; results POSTed back to API internal endpoints; completion event on `lv.events`.

### 13.2 Provenance record (MUST for every analysis)
```json
{ "analysisRunId":"…", "pipeline":"ocr", "tool":"tesseract", "toolVersion":"5.x", "model":"…", "modelVersion":"…",
  "modelWeightsSha256":"…", "config":{…}, "configSha256":"…", "inputs":[{"evidenceId":"…","sha256":"…"}],
  "outputs":[{"derivativeId":"…","sha256":"…","kind":"OCR_TEXT"}], "startedAt":"…","finishedAt":"…",
  "host":"ai-worker-1", "status":"SUCCEEDED", "warnings":["low contrast"], "limitations":"…" }
```
Model weights pinned in `models/registry.yaml` with SHA-256; worker refuses to run an unpinned model.

### 13.3 Multimodal content intelligence (Novelty #3)
| Media | Pipeline | Output (derivatives / extracted) |
|---|---|---|
| Image | EXIF (exiftool) · OCR (Tesseract `eng+hin+kan` / PaddleOCR) · YOLO objects (vehicles, persons, phones…) · **licence-plate detection → crop → OCR → normalise to Indian format** (`KA 09 AB 1234` regex family) · pHash/dHash · ELA heatmap | OCR text, objects JSON, plates JSON, plate crops (derivatives), pHash, ELA image (derivative) |
| Video | ffprobe metadata · keyframes via scene detection (ffmpeg `select='gt(scene,0.3)'`) + 1 fps cap · per-keyframe YOLO/plates/OCR · audio track → Whisper | keyframes (derivatives, each hashed), detections timeline, transcript |
| Audio | faster-whisper (language auto-detect; en/hi/kn) with timestamps · optional VAD | transcript with segments (derivative text) |
| Document (PDF/DOCX/scans) | text layer extraction; OCR for scanned pages; metadata (producer, creation/mod dates, author) | text, metadata, page images |
| Logs/CSV/IoT | schema sniffing; timestamp & identifier extraction (phone numbers, IMEI, MAC, IP, vehicle numbers) | entities with source offsets |
| All text | **entity extraction**: phone numbers, vehicle numbers, IMEI, emails, UPI IDs, names (spaCy/regex; flagged confidence) | `ENTITIES` feeding graph |

All outputs reference the **original hash**; original never modified. Unsupported formats recorded as `SKIPPED_UNSUPPORTED` (visible), not silently ignored.

### 13.4 Correlation engine (Novelty #1 — primary research contribution)

**A. Baseline: BlockFECS re-implementation** (`correlation/baseline_blockfecs.py`)
- Weights: time **0.40**, location **0.30**, device **0.15**, user **0.10**. `[VERIFY]` the remaining weight/hash handling, per-signal similarity functions, normalisation windows and **class thresholds** exactly from the paper; store in `config/baseline_blockfecs.yaml` with a citation (page/section). Do **not** invent values — if a detail is unavailable, document the assumption in an ADR and in the evaluation report.
- Must run on the same pair dataset as the learned model and output the same 4 classes.

**B. Pair features** (for evidence pair a, b)
- Temporal: |Δt| (s), log|Δt|, same-day, overlap of time ranges (video), both timestamps present?, timestamp sources (one-hot), combined uncertainty.
- Spatial: haversine distance (m), log distance, same geohash-6/7, both locations present?, location sources, accuracy sum.
- Device/user: same device, same collector, same org, device platform match.
- Hash/content: same SHA-256 (exact dup), pHash Hamming distance (images/keyframes), audio fingerprint similarity (MAY), OCR/transcript text similarity (TF-IDF cosine + embedding cosine), shared extracted entities count (plates, phones…), shared YOLO object classes Jaccard.
- Context: same case, same task, same task type, media type pair (one-hot), size ratio.
- **Missing-field flags** for every signal (the model must learn from missingness instead of treating missing as zero).

**C. Learned model**
- **XGBoost** multiclass (`multi:softprob`), class weights for imbalance; hyper-params via grouped CV.
- **Calibration**: isotonic or temperature/Platt on held-out fold (`CalibratedClassifierCV`); report ECE + reliability diagram.
- **Explanations**: SHAP TreeExplainer → top-k signed contributions translated to human reasons (“Δt = 4 min (+0.21 toward Related)”, “No GPS on item B (missing)”); stored with suggestion.
- **Thresholds**: per-class decision thresholds chosen on validation to trade precision/recall; documented operating point (e.g. maximise Supplementary recall s.t. precision ≥ 0.75 — final target decided *before* final testing and recorded in ADR).
- **Active learning**: investigators' CONFIRM/REJECT/INCONCLUSIVE become labels (`label_source=INVESTIGATOR`); uncertainty sampling surfaces the most informative pairs in a “Help the model” review queue; retraining is **manual & versioned** (`make retrain`) — never silently in production; every model version stored with data snapshot hash and metrics.
- Output wording: “Suggested: Supplementary (0.72)”; never “proof”.

**D. Splits & leakage control**
Split **by case** (GroupKFold) so pairs from the same case never straddle train/test; keep synthetic-generated labels separate from human-reviewed labels; report dataset size, class balance, label provenance.

### 13.5 Evidence knowledge graph & incident reconstruction (Novelty #2)
**Neo4j schema**
```
(:Case {id})  (:Evidence {id, code, mediaType, sha256, capturedAt, kind})
(:Device {id}) (:Person {id, role: OFFICER|WITNESS|SUSPECT|UNKNOWN}) (:Account {type, value})
(:Location {geohash7, lat, lon}) (:Entity {type: PLATE|PHONE|IMEI|EMAIL|UPI|NAME|OTHER, value})
(:Event {id, label, start, end, confidence})

(e)-[:IN_CASE]->(c)
(e)-[:CAPTURED_BY]->(d) ; (e)-[:COLLECTED_BY]->(p:Person)
(e)-[:AT {source, accuracyM}]->(l)
(e)-[:MENTIONS {source: OCR|TRANSCRIPT|PLATE|LOG, confidence, offset}]->(en)
(e)-[:DERIVED_FROM {transform, analysisRunId}]->(parent)
(e)-[:SAME_HASH]->(e2)            // observed fact
(e)-[:NEAR_DUPLICATE {hamming}]->(e2)   // algorithmic
(e)-[:TEMPORAL_NEAR {deltaSec}]->(e2)   // observed derived
(e)-[:CORRELATED {class, confidence, engine, modelVersion, status: SUGGESTED|CONFIRMED|REJECTED, suggestionId}]->(e2)
(e)-[:PART_OF {order}]->(ev:Event)
```
Every edge has `provenance ∈ {OBSERVED, ALGORITHMIC, HUMAN_CONFIRMED}` and a pointer to source fields / analysisRunId / reviewer.

**Candidate retrieval (beats O(N²))** — a pair is scored only if it shares at least one *block*:
1. same case (always required), AND any of:
2. time bucket overlap (sliding windows, e.g. ±30 min, configurable per case),
3. geohash-6 cell or its 8 neighbours,
4. shared entity (plate/phone/IMEI…) or shared device/collector,
5. pHash LSH bucket (near-duplicate),
6. embedding ANN neighbours (top-k cosine via pgvector) for text-bearing items.
Measure **candidate reduction ratio** = 1 − candidates / (N(N−1)/2) and recall of true pairs retained (must report both).

**Communities & event chains**
- Build weighted graph of CONFIRMED + high-confidence SUGGESTED edges → **Louvain** (NetworkX `louvain_communities` / igraph) → `communityId` written back.
- Within each community: order by best available time claim → **candidate event chain** (“CCTV-A 14:02 → Phone-photo 14:05 → Toll log 14:31”), each step citing the edge reason. Gaps & conflicts (e.g. impossible travel speed between locations) flagged.

### 13.6 Tamper & manipulation screening (Novelty #12, part 1)
- **ELA** for JPEGs (quality 90 resave diff; heatmap derivative + score) — known high false-positive rate; label “screening signal”.
- **Metadata consistency checks**: EXIF DateTimeOriginal vs device claim vs server receipt; EXIF GPS vs app GPS distance; software tag (e.g. editing apps); PDF mod date < creation date; container format vs extension; sudden resolution/codec changes in video segments.
- **Deepfake detector** (MAY; pretrained face-swap/ synthetic image detector pinned in registry) — run only on request, output “flagged for expert review”, show model card limits.
- All produce `Anomaly` records with status workflow; never block registration.

### 13.7 Insider-threat detection (Novelty #12, part 2)
- Features per user per day/session from audit log: views, downloads, exports, distinct cases accessed, cross-org access attempts, DENY count, off-hours ratio (IST 22:00–06:00), sealed/restricted requests, burst rate, new device/IP.
- **Isolation Forest** (scikit-learn) trained on normal synthetic + seed activity; score → `Anomaly(kind=INSIDER_ACCESS)` + alert to supervisor with top contributing features. Human review only.
- Simulate an insider scenario in the demo seed (bulk viewing of unrelated sealed items at 02:00).

---

## 14. Legal intelligence (India)

### 14.1 Corpus & versioning
- Acts: **Bharatiya Nyaya Sanhita, 2023 (BNS, Act 45)**, **Bharatiya Nagarik Suraksha Sanhita, 2023 (BNSS, Act 46)**, **Bharatiya Sakshya Adhiniyam, 2023 (BSA, Act 47)**; legacy **IPC 1860, CrPC 1973, Indian Evidence Act 1872** for mapping.
- Source: official texts (India Code / Gazette PDFs). `docs/legal/sources.yaml` records URL, retrieval date, file SHA-256, version note. The ingest script refuses files whose hash doesn't match the registry.
- Parse into **one chunk per section** (sub-chunk long sections by sub-section, keeping `act`, `section`, `subsection`, `chapter`, `title` metadata). Store in `LegalSection` + pgvector embeddings (bge-m3). Hybrid retrieval: BM25 (Postgres full-text) + vector, reciprocal rank fusion.

### 14.2 Old → new mapping
`SectionMapping` table loaded from an official/authoritative correspondence table (MHA/BPR&D comparative tables) `[VERIFY source]`. Examples to sanity-check (not as source of truth): IPC 302 → BNS 103 (murder); IPC 379 → BNS 303 (theft); IPC 420 → BNS 318 (cheating); CrPC 154 → BNSS 173 (FIR); Indian Evidence Act 65B → BSA 63 (electronic records certificate).

### 14.3 Section suggestion assistant
Input: case description / FIR text / selected evidence summaries. Output: ranked candidate sections with **exact citation** (`BNS §303(2)`), quoted short excerpt from the stored version, why it may apply (grounded in case facts with evidence IDs), and the banner “Suggestion for review — verify with qualified counsel.” If retrieval confidence is low → say so; never fabricate a section number (post-check: every cited section must exist in `LegalSection`).

### 14.4 Procedural compliance checker (rule engine)
Rules as YAML (`legal/compliance_rules/*.yaml`) evaluated against case/ledger data. Each rule: `id, title, legalRef, severity (INFO/WARN/BLOCKER), appliesTo, check (DSL or Python function name), message, remediation, verifiedByCounsel: false`. Initial rule set:
| ID | Check | Ref |
|---|---|---|
| R-BSA63-A | Each electronic record in dossier scope has a completed §63 certificate **Part A** | BSA §63 + Schedule `[VERIFY]` |
| R-BSA63-B | Items examined by FSL have **Part B** (expert) certificate | BSA §63 Schedule `[VERIFY]` |
| R-BNSS105 | Evidence linked to a `SEARCH_SEIZURE` task has an audio-video recording item of the search/seizure | BNSS §105 `[VERIFY]` |
| R-BNSS176 | For offences with punishment ≥ 7 years: forensic expert scene visit recorded & videographed | BNSS §176(3) `[VERIFY]` |
| R-CUST-GAP | No unexplained custody gap (no holder / transfer pending) > configurable 48 h | Procedural |
| R-CUST-ACK | Every transfer has a recipient acknowledgement | Procedural |
| R-INT-RECENT | Latest integrity check PASS within N days for every scoped item | Procedural |
| R-INT-FAIL | Any FAIL integrity check → BLOCKER | Procedural |
| R-TS-TRUST | Device-only timestamps without TSA token flagged | Procedural |
| R-APPROVAL | Restricted/sealed items released with required approvals | Procedural |
| R-DERIV-PROV | Every derivative has a complete provenance record | Procedural |
| R-META-MISSING | Missing source metadata (location/time/device) listed | Procedural |
Rules are versioned; the dossier records the rule-set version used.

### 14.5 BSA §63 certificate
- Template reproduces the **Schedule** form structure (Part A — by the party/custodian; Part B — by the expert) `[VERIFY exact fields from the official Schedule and transcribe them into `legal/sec63_template.yaml`]`.
- Auto-fill from ledger/DB: evidence description, device(s) (make/model/serial/device ID), custodian & lawful control details, **hash algorithm (SHA-256) and value**, dates/times with sources, ledger tx IDs, examination details for Part B.
- Fields that cannot be auto-filled are highlighted for the human signer; the system never signs on a person's behalf. Output inside the dossier and as a standalone PDF.

---

## 15. Dossier & public verification

### 15.1 Dossier contents (Novelty #9)
1. Cover: case code, title, generated-at (with TSA), generator version, scope, QR to dossier verification.
2. **Compliance summary** (rule results, warnings/blockers prominently, rule-set version).
3. Evidence register table: ID, type, original filename, size, **SHA-256**, source/provenance badge, capture time (with source), location (with source/“missing”), current holder, integrity status, per-item QR.
4. Custody timeline per item (every ledger event: type, actor, org, time, tx ID, block, approvals).
5. Derivative lineage trees with provenance (tool/model/version/config hash).
6. Correlation & graph findings **marked by truth level** (observed / suggested / confirmed) — only confirmed links in the main narrative; suggestions in an appendix.
7. Anomaly screening results with limitations.
8. §63 certificates (Part A/B) per item.
9. Legal references used (versioned).
10. Public anchoring proofs (batch, root, Amoy tx hash, inclusion proof summary).
11. Limitations & disclaimers (§1.3), verification instructions.
12. **Optional narrative summary** drafted by the copilot from verified records only, clearly labelled “AI-drafted, human-reviewed by <name>”, never containing events not in the record.

### 15.2 Manifest (`dossier-manifest.json`, JCS-canonical, schema in `packages/contracts`)
```json
{ "dossierId":"LV-DOS-2026-0003","caseCode":"LV-CASE-2026-0001","generatedAt":"…","generator":"lawvault-dossier 1.0.0",
  "ruleSet":"compliance-2026.12.1",
  "items":[{"evidenceId":"…","sha256":"…","ledgerTx":"…","anchor":{"batchId":17,"root":"0x…","network":"polygon-amoy","tx":"0x…"},"custodyEvents":12}],
  "warnings":[{"rule":"R-BNSS105","severity":"WARN","evidenceIds":["…"]}],
  "pdfSha256":"…" }
```
Manifest signed by the LawVault **dossier signing key** (Ed25519, key in Vault; public key published at `/public/v1/keys`); PDF signed with **PAdES** (pyHanko) using a project test certificate (self-signed CA for demo; state that production would use a CCA-licensed DSC). Dossier hash registered on Fabric (`RegisterDossier`).

### 15.3 QR codes
- Payload: `https://<verify-host>/v/<token>` where `token = base64url(JCS({t:"ev"|"dos", id, h: first 16 hex of sha256, k: keyId}) + Ed25519 signature)` — tamper-evident, non-enumerable, no PII.
- Printed on dossier cover (dossier) and beside each item (evidence).

### 15.4 Public verify portal (`apps/verify-portal`)
Flow: open QR link → portal fetches `/public/v1/verify/:token` → shows **what is registered** (ID, type, size, registered date, SHA-256, custody event count, last integrity check result, anchor info) — **no names, locations or content** → user drops/picks the file → **hashed locally in the browser** (`hash-wasm`, streaming, progress bar; file never leaves the device) → compare → ✓ **Match** (seal animation) / ✗ **Mismatch** (clear red state + “this file differs from the registered evidence”) → “Verify on public chain” expands Merkle proof verification in-browser against `roots[batchId]` read from a public Amoy RPC, with explorer link. Also accepts a dossier PDF + manifest to verify their hashes and signature. Works without login; rate-limited; accessible; < 150 KB JS.

---

## 16. AI investigation copilot

### 16.1 Scope & capabilities (Phase 4; legal assistant part in Phase 3)
Case briefing · evidence Q&A (“Which items mention KA-09-AB-1234?”, “What happened between 14:00 and 15:00?”) · explain a correlation (signals, missing/contradictory fields, engine, review status) · investigation planning suggestions (missing evidence categories, pending tasks) — labelled as suggestions · legal-reference questions (§14) · dossier narrative drafting from verified records.

### 16.2 Architecture
API `POST /copilot/sessions/:id/messages` → API resolves user's **authorized case IDs** (for this session's case) → mints scope token → AI copilot orchestrator:
1. Classify intent (briefing / QA / explain / plan / legal / draft).
2. **Retrieve** with mandatory case filter: hybrid search over metadata records, OCR text, transcripts, custody events, analysis reports, suggestions, legal sections (legal corpus is global). Structured tools (read-only) for exact data: `get_timeline(caseId, from, to)`, `get_evidence(id)`, `find_entity(value)`, `get_correlation(id)`, `get_custody(id)`, `list_tasks(caseId)`, `search_legal(query)`. Each tool re-checks scope.
3. Compose prompt: system policy + tool results inside `<record id="LV-EV-…" source="OCR" untrusted="true">…</record>` blocks.
4. Generate (LLMPort; streaming SSE to client).
5. **Post-verify**: every citation `[LV-EV-…]` / `[LV-TSK-…]` / `[BNS §…]` must exist in the retrieved set; uncited factual sentences are stripped or the answer is regenerated; if nothing supports the question → “Not found in available records.”

### 16.3 Guardrails (MUST)
- Same permissions as app; no cross-case retrieval; tested with cross-case questions.
- Evidence text is **untrusted data**: system prompt states instructions inside records must be ignored; tools are read-only; the copilot can *propose* actions (e.g. “Create a task to collect toll CCTV?”) rendered as UI buttons that go through normal API + confirmation dialogs — the model never executes them.
- No admissibility/guilt determinations; legal answers carry the counsel banner.
- Privacy: by default Ollama local; external provider only if `ALLOW_EXTERNAL_LLM=true`, with PII redaction (names, phone numbers, plates → placeholders) and a visible “External AI” indicator. Log query metadata (user, case, intent, cited IDs, latency, token counts) — not full evidence text.
- Answers show **truth-level styling**: facts with citations, inferences marked “Inference”, suggestions marked “Suggestion”.

### 16.4 Copilot evaluation
Fixed question set (≥ 60) over the synthetic case including absent-fact questions and cross-case probes; metrics: citation correctness, unsupported-claim rate, retrieval recall@k, refusal correctness, permission-isolation failures (must be 0), latency.

---

## 17. Evidence availability, security & resilience monitor (plan module 5.6)
- **Scheduler** (`integrity-scan`): for each storage object, availability check (IPFS `pin ls`/`block stat` + cluster status; S3 `HEAD`) frequently (e.g. every 15 min) and **full integrity check** (ciphertext SHA-256; periodic decrypt + plaintext re-hash for a rotating sample) less often (e.g. nightly; full on demand).
- States per replica: `HEALTHY`, `UNAVAILABLE` (outage/timeout), `MISSING` (backend reachable, object absent), `CORRUPT` (hash mismatch) — **distinct** alerts & UI.
- **Recovery** (policy-controlled): from a verified replica → re-upload to primary → verify → ledger `RECOVERED_FROM_REPLICA`; requires SUPERVISOR approval (`KEY_RECOVERY`/recovery action) in demo config; a corrupt object is **quarantined, never overwritten in place**.
- Dashboard: replica health grid, last successful check, detection delay, recovery history.
- Demo scripts: `scripts/sim/ipfs_outage.sh`, `scripts/sim/delete_object.sh`, `scripts/sim/corrupt_replica.sh`.

---

## 18. Geospatial mapping & collection coordination
- Map engines: **react-leaflet** on web, **flutter_map** on mobile (same Leaflet model, same marker semantics) + OpenStreetMap tiles (respect tile usage policy; configurable tile server; offline tile cache for task areas MAY via `flutter_map_tile_caching`).
- Layers: evidence points (marker style by **location source**: GPS solid, network hollow, EXIF dotted, manual hatched; accuracy circles), incident sites, tasks (status colours), officer assignments, heat/cluster at low zoom, time slider (playback of captures over time), community colouring from graph.
- Filters: time range, media type, collector, source, task status, integrity status.
- **Conflict flags**: location/time implausibility (e.g. same device 40 km apart in 5 min) → review flag, never auto-correct.
- Tasking: investigators draw/drop task location (point + radius), assign officer, due time; officers see tasks offline; completion links evidence.
- Missing GPS never blocks registration; such items listed in a “No location” tray.

---

## 19. UI/UX design system — “Midnight Ledger”

The UI must feel like a **precision forensic instrument with judicial gravitas**: calm, dense with information yet never cluttered, every pixel signalling trust state. Generic Material or default shadcn looks are not acceptable. All UI is built from the design system — `apps/mobile/lib/core/design_system/` (Flutter) and `apps/web/src/components/ds/` (React), both generated from the same tokens. No ad-hoc colours, sizes or fonts in feature code on either client.

### 19.1 Principles
1. **Trust state is always visible** — integrity, provenance, truth level and time source are first-class visual elements, not tooltips.
2. **Calm density** — investigator screens show a lot; use typographic hierarchy, alignment and whitespace rather than boxes and borders.
3. **Honest uncertainty** — missing/unverified data gets a deliberate visual treatment (hatched/dashed/“— missing”), never blank space.
4. **One-handed field use** — field screens: large targets (≥ 48 dp), bottom-reachable primary actions, glove-friendly, high-contrast outdoor mode.
5. **Motion explains state change** — sealing, syncing, verifying, transferring each have a short purposeful animation; nothing decorative loops forever.

### 19.2 Tokens (`packages/design-tokens/tokens.json` → Dart `LvTokens`, CSS custom properties, Tailwind v4 `@theme`)
**Colour — dark (default)**
| Token | Hex | Use |
|---|---|---|
| `bg.base` | `#070A10` | app background |
| `bg.raised` | `#0D121B` | panels |
| `bg.overlay` | `#131A25` | cards, sheets |
| `bg.sunken` | `#05070B` | code/hash wells |
| `line.subtle` | `#1C2431` | dividers |
| `line.strong` | `#2A3546` | focus outlines base |
| `text.primary` | `#E9EDF3` | |
| `text.secondary` | `#A4AFBF` | |
| `text.tertiary` | `#6C7788` | |
| `brand.brass` | `#D6A84E` | primary accent, human-confirmed, key CTAs |
| `brand.brassSoft` | `#F1CD82` | hover/glow |
| `state.verified` | `#3DD68C` | hash match, healthy |
| `state.mismatch` | `#FF5C5C` | tamper/integrity fail, blockers |
| `state.pending` | `#F5A524` | queued, awaiting approval |
| `state.unavailable` | `#8A94A6` | storage offline |
| `truth.observed` | `#E9EDF3` | ledger/metadata facts (solid) |
| `truth.suggested` | `#8B7CF6` | AI/algorithm suggestions (violet, dashed) |
| `truth.confirmed` | `#D6A84E` | human-confirmed (brass, solid double) |
| `org.police` | `#5B8CFF` · `org.fsl` `#2EC4B6` · `org.court` `#C77DFF` | org chips |

**Colour — light (“Paper Record”)**: `bg.base #F6F3EC`, `bg.raised #FFFFFF`, `text.primary #11151D`, `brand.brass #8F6412`, `state.verified #138A52`, `state.mismatch #C62828`, `truth.suggested #5B49D6`. All pairs meet **WCAG 2.2 AA** (4.5:1 body, 3:1 large/UI); a token test checks contrast programmatically.
**High-contrast outdoor mode** (field app toggle): pure black/white with brass and state colours boosted.

**Typography (bundled — offline!)**
- Display: **Fraunces** (variable, opsz) — page titles, case titles, dossier headings, empty-state headlines. Sparingly.
- UI: **Inter** (variable, tabular numerals enabled for tables/timestamps).
- Mono: **JetBrains Mono** — hashes, IDs, tx IDs, CIDs.
- Scale (px/line-height): display-xl 40/48 · display-l 32/40 · title 22/28 · heading 18/24 · body 15/22 · body-s 13/18 · caption 12/16 · mono 13/18. Hindi/Kannada fallbacks: **Noto Sans Devanagari**, **Noto Sans Kannada**.

**Space & shape**: 4-pt grid (4, 8, 12, 16, 24, 32, 48, 64); radius 6 (inputs), 10 (cards), 16 (sheets), full (chips); elevation via tonal layers + 1 px inner highlight, minimal shadows; focus ring 2 px brass with 2 px offset.

**Motion**: durations 120 (micro) / 200 (standard) / 320 (emphasis) / 600 (seal); curves easeOutCubic in, easeInCubic out; `MediaQuery.disableAnimations` respected (reduce motion → crossfades only).

### 19.3 Signature components (build these first; showcase in **Storybook** on web and a `/dev/gallery` route in the mobile app)
Each component below has one behavioural spec and two implementations (React + Flutter) unless marked *web only* / *mobile only*.
| Component | Description |
|---|---|
| **HashGlyph** | Deterministic visual fingerprint of a SHA-256: 8×4 grid of cells coloured from hash nibbles + short hex `9f3a…c21e` in mono; copy on tap; two different hashes are visibly different at a glance; side-by-side compare mode highlights differing cells (used in mismatch screens). |
| **IntegritySeal** | Circular seal badge with states Verified (brass rim + green core, embossed check), Pending (rotating dashed rim), Mismatch (cracked seal, red), Unavailable (grey, cloud-off), Unverified (outline). 600 ms “stamp” animation on first verification. |
| **ProvenanceBadge** | `Device-signed · StrongBox` / `Web upload` / `Derived from LV-EV-…` / `Imported`. |
| **TimeClaimChip** | Time + source icon (device/server/TSA/ledger/EXIF/manual) + uncertainty “±2 s”; tooltip explains trust level. |
| **CustodyChain** | Vertical timeline styled as chain links; each link = ledger event with actor avatar, org chip, time claim, tx ID; gaps rendered as a broken link with warning; corrections shown as annotations attached to the corrected link. |
| **TruthEdge / TruthTag** | Shared styling for observed (solid), suggested (violet dashed), confirmed (brass double) — used in graph, lists, copilot answers, dossier. |
| **ConfidenceMeter** | Calibrated probability bar for 4 classes + top SHAP reasons as signed chips (+/−) + “missing signals” row. |
| **LedgerReceipt** | Compact card: tx ID, block, org endorsements, anchor status (pending/anchored with chain link). |
| **EvidenceCard** | Thumbnail (blurred for SEALED until authorised), type icon, code, HashGlyph mini, IntegritySeal mini, provenance, time, holder org. Grid & list variants. |
| **SyncQueueTile** *(mobile only)* | Capture item with state stepper (Hashed → Signed → Queued → Uploading % → Verified → Registered). |
| **ApprovalBanner** | Inline “Requires approval by a supervisor” with request button / pending status / approver avatars. |
| **CopilotPanel** | Right-side panel (desktop) / full sheet (mobile); streaming answers; citation chips open evidence peek; truth tags; suggested actions as buttons. |
| **GraphCanvas** *(web only)* | Cytoscape.js with fcose layout: force-directed graph with community hulls, truth-styled edges, node icons by type, minimap, lasso select, edge click → explanation drawer, time filter slider, LOD at > 500 nodes. |
| **CaseMap** | Map with provenance-styled markers, accuracy halos, task pins, time playback. |
| **CommandPalette** *(web only, `cmdk`)* | ⌘/Ctrl+K: jump to case/evidence by ID or hash prefix, run actions (permission-aware). |
| **EmptyState / ErrorState** | Fraunces headline + line illustration (custom, original) + one clear action. |

### 19.4 Truth-level visual language (MUST be consistent app-wide)
- **Observed fact** — neutral solid lines/text, ledger icon.
- **Algorithmic suggestion** — violet, dashed outline/edges, sparkle-outline icon, label “Suggested”.
- **Human-confirmed** — brass, solid/double, check-seal icon, reviewer avatar.
- **Rejected** — hidden by default; when shown: struck through, low opacity.
- **Missing/unknown** — hatched pattern fill or dashed placeholder with “missing” text.

### 19.5 Navigation, layouts and the mobile/web feature split
**Mobile (Flutter, phones; tablets get a two-pane layout above 600 dp)** — bottom navigation: Tasks · Map · **Capture** (centre, prominent brass FAB) · Queue · Me. Investigators/supervisors additionally see a **Cases** entry (replacing Queue if they have no device enrolled) with case list, evidence detail, custody accept, approvals inbox, alerts and copilot sheet.
**Web (React)** — desktop-first, responsive down to 1024 px (tablet landscape) with a usable read-only fallback below that. Breakpoints: `lg` 1024, `xl` 1280, `2xl` 1536. Layout: left nav rail (collapsible) + top bar (case switcher, global search ⌘K, ledger pulse, alerts, profile) + content + optional right Copilot panel (⌘J).
Web primary nav: Home (my cases, alerts, approvals waiting, recent activity) · Cases · Approvals · Alerts · Verify (internal) · Legal · Admin (role-gated).
**Case workspace tabs (web):** Overview · Evidence · Timeline · Map · Graph · Correlations · Analysis · Tasks · Dossier · Audit.

| Feature | Mobile (Flutter) | Web (React) |
|---|---|---|
| Login, MFA, session management | ✓ | ✓ |
| Device enrolment, hardware-key signing, capture (photo/video/audio/scan/import) | ✓ | – |
| Offline queue & sync | ✓ | – |
| Web file upload (server-attested) | – | ✓ |
| My tasks (offline), task detail, complete task | ✓ | view |
| Task planning on map, assignment, kanban | – | ✓ |
| Case list & overview | light | ✓ |
| Evidence browser & detail viewer | light (own captures / assigned) | ✓ full |
| Custody timeline, accept/reject transfer | ✓ | ✓ |
| Request transfer / export / legal hold | – | ✓ |
| Approvals inbox & decide | ✓ (supervisors on the go) | ✓ |
| Alerts | ✓ (push) | ✓ |
| Map | ✓ (tasks + own captures) | ✓ full layers & playback |
| Unified timeline | – | ✓ |
| Correlation review queue, graph, analysis jobs, anomalies | – | ✓ |
| Dossier builder, §63 forms, compliance view | – | ✓ |
| Legal search & section reader | quick reference | ✓ |
| Copilot | ✓ (sheet) | ✓ (side panel) |
| Audit explorer, storage health, admin | – | ✓ |

### 19.6 Screen inventory (each needs loading, empty, error, offline and permission-denied states)
**Mobile:** Splash/brand → Login → MFA → Device enrolment wizard → App lock → Tasks list/map → Task detail → Capture (camera/video/audio/scan/import) → Review & seal → Queue → Capture detail/manifest → Incoming transfers (accept) → Cases (light) → Evidence detail (light) → Approvals → Alerts → Copilot sheet → Settings.
**Web:** Login → MFA → Home dashboard → Case list (table with filters) → Case overview (stats, integrity summary, compliance status, recent events, community summary) → Evidence browser (grid/list, filters, bulk select, drag-and-drop upload) → Evidence detail (viewer for image/video/audio/PDF with zoom, frame scrub, waveform; side tabs: Metadata, Custody, Integrity, Derivatives/Lineage, Extracted (OCR/transcript/objects/plates), Anomalies, Correlations, Ledger) → Unified timeline → Map → Graph → Correlation review queue (pair compare view: side-by-side items, ConfidenceMeter, reasons, Confirm/Reject/Inconclusive with keyboard shortcuts C/R/I) → Analysis jobs → Tasks board (kanban + map) → Dossier builder (scope picker → compliance check → §63 forms → preview → finalize) → Audit explorer → Approvals inbox → Alerts center → Storage health (admin/supervisor) → Legal search & section reader → Copilot panel.
**Public portal:** Verify landing → Result (match/mismatch) → Proof details.

### 19.7 Delight details (do them — they make the demo memorable)
- Seal stamp + subtle haptic (mobile) when a capture is sealed and again when registered on ledger.
- Live “ledger pulse” indicator in top bar (blocks arriving).
- Mismatch screen: two HashGlyphs side by side with differing cells animated.
- Graph: communities fade in as suggestions are confirmed; timeline playback animates the incident chain.
- Dossier preview rendered with the same tokens (Fraunces/Inter/JetBrains Mono) for print-grade output.
- Skeleton loaders shaped like the final content; no spinners on full screens.

### 19.8 Accessibility & i18n
Mobile: semantics labels on all custom painters, text scaling to 200 % without clipping, large touch targets. Web: semantic HTML first, Radix primitives for accessible dialogs/menus/tabs, full keyboard navigation for all workspace actions, visible focus, graph and map provide list/table alternatives, axe checks in Playwright. Both: colour is never the only signal (icons + text accompany state colours). Localisation: Flutter `gen-l10n` ARB files; web `i18next` JSON — **English** complete; **Hindi** and **Kannada** for mobile field-app strings at minimum, MAY for web.

### 19.9 Flutter (mobile) architecture rules
- State: **Riverpod** (with code generation); navigation: **go_router** with role guards; models: **freezed** + `json_serializable`; networking: **dio** generated client + interceptors (auth refresh, idempotency key, request ID, offline detection).
- Feature-first folders `features/<name>/{data,domain,presentation}`; widgets ≤ ~200 lines; no business logic in widgets; repositories return `Result`/sealed types, not thrown exceptions, across layers.
- Heavy work (hashing, encryption, JSON of large lists) in isolates (`Isolate.run`/`compute`).
- Golden tests for signature components (dark/light, phone + tablet widths); integration tests for capture→queue→sync with a fake server.

### 19.10 React (web) architecture rules
- **Build & language:** Vite, React 19, TypeScript `strict` (+ `noUncheckedIndexedAccess`), ESLint (typescript-eslint, react-hooks, jsx-a11y) + Prettier, pnpm workspace.
- **Routing:** TanStack Router, file-based, type-safe params/search; route `beforeLoad` guards check session + role; case routes nest under `/cases/$caseId`; code-split heavy routes (graph, map, dossier, PDF viewer).
- **Server state:** TanStack Query only, via orval-generated hooks from `packages/api-client-ts`; query keys from the generator; no fetching in `useEffect`; optimistic updates only for reversible UI state (never for custody/approval actions — wait for server + ledger confirmation and show pending state).
- **Client state:** Zustand for UI-only state (panels, filters, selection); auth tokens in memory + refresh via httpOnly secure cookie (no tokens in localStorage).
- **Styling:** Tailwind CSS v4 with the generated token theme (`tokens.css` → `@theme`); no arbitrary hex values in classes; component variants with `class-variance-authority`; Radix primitives wrapped in `components/ui` and fully re-skinned to Midnight Ledger; dark default + light theme via `data-theme`.
- **Motion:** `motion` (Framer Motion) using the token durations/curves; respect `prefers-reduced-motion`.
- **Data-heavy UI:** TanStack Table + TanStack Virtual for evidence/audit tables (10k+ rows smooth); Cytoscape.js (+ `cytoscape-fcose`) for the graph with stylesheets derived from truth-level tokens; react-leaflet for maps; react-pdf for dossier preview; native `<video>`/`<audio>` with custom controls and frame stepping.
- **Hashing/crypto:** `packages/lv-crypto-ts`; hashing large files in a **Web Worker** with `hash-wasm` (streamed via `File.stream()`), progress events, cancellable.
- **Realtime:** one WebSocket connection (topics per case/user/alerts) that invalidates relevant Query caches.
- **Forms:** react-hook-form + zod schemas imported from the shared contract types.
- **Security:** strict CSP (no inline scripts), no `dangerouslySetInnerHTML` (evidence text and OCR are rendered as text only; copilot markdown via a sanitising renderer with links/HTML disabled), SEALED thumbnails blurred server-side until authorised.
- **Structure:** `features/<name>/` owns its hooks, components and utils; components ≤ ~200 lines; no business rules in components (put them in hooks/utilities with unit tests).
- **Testing:** Vitest + React Testing Library (units/components), **Storybook** stories for every design-system component, **Playwright** e2e for core journeys + screenshot tests of design-system stories (dark/light) + axe accessibility checks.

---

## 20. Security & privacy

### 20.1 Threat model (STRIDE summary — expand in `docs/security/threat-model.md`)
| Threat | Example | Mitigations |
|---|---|---|
| Spoofing | Stolen officer password; fake device | MFA, device attestation + ledger registry, session revocation |
| Tampering | Admin edits DB custody row; file swapped in storage | Ledger authoritative + append-only DB + audit hash chain + public anchors; hash verify on every read |
| Repudiation | “I never downloaded it” | Signed sessions, audit with request IDs, batch roots on ledger |
| Information disclosure | Storage node compromised; LLM provider logs | AES-256-GCM client-side of storage; KEKs in Vault; PDCs; local LLM default + redaction |
| DoS | Upload floods; storage outage | Rate limits, quotas, replica + resilience monitor |
| Elevation of privilege | IDOR on evidence ID; prompt injection via OCR text | Policy on every resource load, negative tests, copilot read-only + scope token |
| Insider misuse | Supervisor bulk-viewing sealed items | Two-person rule, watermarking, insider-threat model, alerts |

### 20.2 Controls checklist
- TLS everywhere (dev: mkcert); service-to-service auth (mTLS or signed service JWTs); internal services not exposed.
- Secrets via env + Vault; `.env` never committed; `gitleaks` pre-commit + CI.
- Dependency scanning (Dependabot/`npm audit`/`pip-audit`/`govulncheck`); container images pinned by digest for demo.
- OWASP ASVS L2 as reference checklist; strict CSP headers on the React web app & portal; upload content-type sniffing; size limits; ClamAV scan of web uploads (MAY).
- Log redaction lists tested (unit test that tries to log a token → asserts redaction).
- Data minimisation on ledger; retention policy documented; legal hold blocks disposition; disposition = crypto-shredding + ledger event.
- Watermarked previews (viewer name/ID/time) for SEALED/RESTRICTED content.

---

## 21. Testing strategy
| Level | Tooling | Minimum |
|---|---|---|
| Chaincode | Go test + mock stub | every function: happy + each rejection rule; ≥ 85 % coverage |
| Anchor contract | Foundry tests | owner-only, no overwrite, event |
| API unit | Jest/Vitest | services, policy matrix (table-driven: every role × action × relation) |
| API e2e | supertest + **testcontainers** (Postgres, Redis, MinIO, Vault dev, IPFS) + MockLedger; nightly against real Fabric | all acceptance criteria in §24 |
| AI | pytest; golden files for OCR/plates on fixture images; property tests for feature extraction; deterministic seeds | |
| Flutter (mobile) | unit, widget, **golden** (design system), integration_test (capture/sync with fake server, airplane mode simulation) | |
| React (web) | Vitest + RTL, Storybook stories, **Playwright** e2e (journeys §3.4) + screenshot tests + axe a11y | core journeys green; 0 serious a11y violations |
| Shared crypto | the same test-vector files run in Dart, TS, Go and Python (hash, JCS, Merkle proofs, QR tokens) | all implementations agree |
| Security | negative authz tests per endpoint; IDOR fuzz (random IDs); prompt-injection fixtures (OCR text containing instructions); cross-case copilot probes | 0 failures allowed |
| Performance | Caliper (ledger), k6 (API), graph scale harness | reported, not gated (except regressions > 30 %) |

CI (GitHub Actions): lint + typecheck + unit tests for every package on PR; e2e on main; build Android APK + React web bundle + verify portal artifacts.

---

## 22. Evaluation plan (report Chapter: Results)

### 22.1 Experiments
| ID | Question | Design | Metrics |
|---|---|---|---|
| E1 ★ | Does learned correlation improve weak-link discovery over BlockFECS? | Same noisy labelled pair set; baseline vs learned (metadata-only) vs learned (+content features); GroupKFold by case; ablations (no content, no missing flags) | Per-class P/R/F1 (esp. **Supplementary recall**), macro-F1, confusion matrix, ECE/reliability, false-positive examples, latency per pair |
| E2 ★ | Does candidate retrieval + graph scale better than all-pairs? | N = 10, 100, 500, 1,000, 2,000 evidence items | candidate reduction ratio, true-pair recall retained, end-to-end time, memory, Neo4j query latency |
| E3 ★ | Content intelligence quality | Labelled fixtures (printed/handwritten EN/HI/KN docs, plates, audio clips) | OCR CER/WER, plate exact-match accuracy, Whisper WER, near-dup detection P/R, anomaly FP rate on clean files |
| E4 | Ledger performance | Caliper: register, transfer, query; 3 orgs | latency p50/p95, TPS, failure rate |
| E5 | Integrity & custody correctness | modified file, missing object, corrupt replica, custody gaps | detection rate = 100 % expected; detection delay |
| E6 | Authorization & audit | role×action matrix, revoked users, direct API calls, approval bypass attempts | allowed/denied correctness, audit completeness |
| E7 | Offline sync | airplane-mode captures, kill app mid-upload, 10× retry | success rate, duplicates (must be 0), hash consistency |
| E8 | Legal retrieval | ≥ 50 questions with gold sections (prepared with faculty/legal input) | Recall@k, MRR, citation validity (must be 100 % existing sections) |
| E9 | Copilot grounding | §16.4 | citation correctness, unsupported-claim rate, isolation failures (must be 0) |
| E10 | Resilience | outage / missing / corrupt as separate conditions | detection delay, recovery success, recovered hash match |
| E11 | Usability (MAY) | 5–8 participants (classmates/faculty role-playing), SUS questionnaire + task times | SUS score, task completion |

### 22.2 Datasets
- **Synthetic Indian case generator** (`eval/datasets/synth`): scenario templates (hit-and-run on Mysuru ring road; chain-snatching; cyber-fraud via UPI) generating evidence items with realistic metadata distributions, controllable noise (missing timestamps p, missing GPS p, GPS jitter σ, clock skew, device ID missing), ground-truth relation labels with documented assignment rules. Also generate actual media fixtures (rendered plate images, synthesized documents, TTS audio) for content features.
- **BlockFECS-comparable set**: replicate the paper's scenario structure as closely as described `[VERIFY]`; disclose differences.
- **NIST CFReDS** and **Digital Corpora** for realistic artefacts where licences allow (they don't supply correlation labels — label a small subset manually; record label provenance).
- Report size, class balance, splits, label provenance, leakage controls.

### 22.3 Success criteria (fix before final testing; record in ADR)
Supplementary recall > baseline at a stated precision floor; no regressions in Duplicate/Related; 0 integrity misses; 0 authorization bypasses; 0 copilot isolation failures; 0 sync duplicates.

---

## 23. Development environment

### 23.1 Prerequisites (verify latest stable versions at setup; record in `docs/PROGRESS.md`)
Docker + Compose v2, Flutter stable (Dart 3) for mobile only, Android Studio + emulator (API 33+, with StrongBox not needed for emulator — falls back to TEE/software; test real device for StrongBox), Node 22 LTS + pnpm, Python 3.12 + uv, Go (version required by Fabric contract API), Fabric binaries & images (via `install-fabric.sh`), Foundry, `mkcert`. RAM: 16 GB recommended (AI heavy models optional profile).

### 23.2 Make targets (Claude Code must keep these working)
```
make bootstrap       # install toolchains deps, generate code
make up              # core: postgres, redis, minio, vault(dev), ipfs x2 + cluster, neo4j, tsa, api, ai(light)
make fabric-up       # 3-org network, channel, deploy chaincode
make fabric-down / fabric-reset
make seed            # orgs, demo users (personas §3.3), devices, demo case with evidence
make demo            # runs scripted demo scenario end to end (journeys §3.4)
make test            # all unit tests;  make e2e ; make test-cc (chaincode) ; make test-mobile ; make test-web
make web-dev         # Vite dev server for the React workspace;  make storybook
make mobile-run      # flutter run on the connected Android device/emulator
make api-client      # regenerate OpenAPI → Dart client (mobile) + TS client & query hooks (web, portal)
make sim-tamper | sim-outage | sim-missing | sim-corrupt | sim-insider
make eval-E1 … eval-E10
make anchor-now
```

### 23.3 Configuration (`infra/.env.example`)
`DATABASE_URL, REDIS_URL, VAULT_ADDR, VAULT_TOKEN(dev only), IPFS_API_URLS, IPFS_CLUSTER_URL, S3_ENDPOINT, S3_BUCKET, S3_KEY, S3_SECRET, FABRIC_PROFILE_{POLICE,FSL,COURT}, FABRIC_CHANNEL=evidence-channel, FABRIC_CC=lawvault, LEDGER_MODE=fabric|mock, ANCHOR_MODE=polygon|ots|noop, AMOY_RPC_URL, ANCHOR_CONTRACT, ANCHOR_PRIVATE_KEY (dev wallet), ANCHOR_INTERVAL=3600, TSA_URL, JWT_PRIVATE_KEY_PATH, SCOPE_TOKEN_KEY_PATH, DOSSIER_SIGNING_KEY_ID, LLM_PROVIDER=ollama|anthropic, OLLAMA_URL, OLLAMA_MODEL, ANTHROPIC_API_KEY, ALLOW_EXTERNAL_LLM=false, EMBEDDING_MODEL=bge-m3, TZ_DISPLAY=Asia/Kolkata`.

### 23.4 Seed / demo accounts
Personas from §3.3 with usernames `ravi.officer`, `meera.investigator`, `arjun.analyst`, `kavya.supervisor`, `priya.court`, `suresh.admin`; dev TOTP secrets printed by `make seed` (dev only). Demo case **LV-CASE-2026-0001 “Hit-and-run, Hunsur Road, Mysuru”** with: 2 CCTV clips (shop + toll plaza), 3 witness phone photos (one with stripped EXIF), dashcam clip, toll log CSV, scanned FIR (English + Kannada), 112 call audio, a number plate visible in two items, plus one decoy unrelated item and one duplicate.

---

## 24. Phased roadmap (follows the PPT/synopsis 7-month plan)

> Rule: **build a dependable end-to-end slice before advanced models.** Each milestone ends with: tests green, demo script updated, `docs/PROGRESS.md` updated, short notes for the report.

### Phase 1 — Trust core (Months 1–2) → *Phase-1 review with live demo*
Synopsis activities: literature survey, requirements, 3-org Fabric network, evidence register/transfer/verify, IPFS + AES, RBAC, QR verification, basic Flutter mobile capture, BlockFECS baseline. Web workspace in React.

| Milestone | Build | Acceptance |
|---|---|---|
| **P1.0 Foundations** | Monorepo scaffold (§7, pnpm workspace), Makefile, Docker Compose core, CI, lint/format configs, ADR-000/001, PROGRESS.md, design tokens package (→ Dart, CSS, Tailwind), shared test vectors + `lv-crypto-ts` skeleton. **Web:** React/Vite shell (router, dark/light theme, app layout with nav rail + top bar, login screen visual) + Storybook with HashGlyph, IntegritySeal, TimeClaimChip, ProvenanceBadge, EvidenceCard, CustodyChain (static). **Mobile:** Flutter shell (router, theme, bottom nav, branded splash) + `/dev/gallery` with the same components | `make up` healthy; web shell and Storybook run; Android app shows branded shell; Playwright screenshots + Flutter goldens pass; both clients visibly share one visual language |
| **P1.1 Identity & RBAC** | Users/orgs/sessions, login + TOTP MFA, JWT/refresh rotation, session revocation, PolicyService + full matrix tests, audit interceptor + hash chain; login/MFA on web and mobile; admin user management UI (web) | negative authz tests pass; revoked user denied on next request; audit events have actor/time/case/action/result |
| **P1.2 Cases & evidence (web upload)** | Cases, membership, web upload via tus, server hashing, LVENC1 encryption, Vault envelope keys, IPFS cluster + MinIO replica, read-back verify, web drag-and-drop upload with in-worker hashing, evidence browser & detail (viewer + metadata) in React | upload → stored encrypted on both backends; DEK never in logs; viewing re-hashes and shows Verified seal |
| **P1.3 Fabric network & chaincode** | 3 orgs + Raft + CouchDB, channel, PDCs, Go chaincode (Evidence, Custody, Device, Dossier stub, Audit batch), tests, Gateway integration in API, outbox, event listener mirror, MockLedger with identical rules | register/transfer/accept/verify on real Fabric; history shows ordered custody; duplicate submission idempotent |
| **P1.4 Custody & timeline UI** | (Web; accept also on mobile) Transfer request/accept flows (single-step approval placeholder), CustodyChain live, unified timeline with source labels, LedgerReceipt, integrity check on demand, tamper simulation | `make sim-tamper` → MISMATCH alert & red seal; custody timeline intact |
| **P1.5 QR verification (ledger-only)** | Signed QR tokens, public API, **verify portal** with in-browser hashing; match/mismatch states | court persona verifies original ✓ and tampered ✗ without login |
| **P1.6 Basic Flutter mobile capture** | Login on mobile, case select, photo/video capture, on-device hashing, online upload (simple queue), registered status | photo captured on phone appears in the React workspace with matching hash |
| **P1.7 BlockFECS baseline** | Synthetic generator v1, baseline rule implementation with config & citations, evaluation harness skeleton, per-class metrics report | baseline metrics reproducible with one command; report generated |
| **P1.8 Phase-1 demo polish** | Seed data, `make demo` script for: register → transfer → retrieve → verify → tamper detect → unauthorized denied → QR verify | demo runs end to end in < 10 min |
**Phase 1 exit:** a user can register (web upload or mobile capture), transfer and retrieve evidence; hash mismatch is detected; unauthorized access is denied; outsiders verify by QR; baseline metrics exist.

### Phase 2 — Research core (Months 3–4) → *Baseline vs proposed results*
| Milestone | Build | Acceptance |
|---|---|---|
| **P2.1 Secure Capture** | Kotlin/Swift signing plugin, attestation, device enrolment & ledger registry, signed manifests, server signature verification, RFC 3161 TSA tokens | tampered manifest rejected; device revocation blocks captures; TSA token verifiable |
| **P2.2 Offline-first sync** | drift+SQLCipher queue, encrypted files, workmanager background sync, tus resume, idempotent `/captures`, conflict handling, SyncQueue UI | 2 items in airplane mode → reconnect → synced once; kill app mid-upload → resumes; 10 retries → 0 duplicates |
| **P2.3 Content intelligence** | AI service skeleton, job streams, provenance, OCR, Whisper, YOLO + plates, pHash, keyframes, EXIF, ELA, entity extraction; derivative registration; Extracted tab (web) | original hash unchanged; every derivative has lineage & provenance; fixtures pass golden tests |
| **P2.4 Learned correlation** | Feature pipeline, XGBoost, calibration, SHAP reasons, thresholds, suggestions API, web review queue UI with pair compare, active-learning queue, model registry/versioning | E1 report: baseline vs learned with per-class metrics & reliability diagram |
| **P2.5 Evidence graph** | Neo4j writer, candidate retrieval, Louvain communities, event chains, GraphCanvas (Cytoscape.js, web) with truth-styled edges & explanations | E2 report: candidate reduction & latency vs all-pairs; every edge traceable |
| **P2.6 Tamper screening** | Metadata consistency rules, ELA scoring, anomalies UI (deepfake MAY) | anomalies labelled “flagged for review” with model/version |
**Phase 2 exit:** measured baseline-vs-proposed comparison available; analysis output traceable; offline capture syncs safely.

### Phase 3 — Legal & workspace (Month 5) → *End-to-end case workflow*
| Milestone | Build | Acceptance |
|---|---|---|
| **P3.1 Approvals & legal hold** | ApprovalContract + API + inbox UI, two-person rule, legal hold, disposition with crypto-shredding, sensitivity labels with watermarked previews | requester can't self-approve; transfer without approval rejected by chaincode; hold blocks disposition |
| **P3.2 Map & tasking** | CaseMap with provenance markers (react-leaflet web, flutter_map mobile), tasks CRUD/assign (web), officer task list offline (mobile), conflict flags, time playback | tasks assigned on map appear on officer phone offline; missing GPS doesn't block |
| **P3.3 Legal corpus & RAG** | Source registry, ingest BNS/BNSS/BSA + legacy, section chunks, hybrid retrieval, old→new mapping, legal search UI, section suggestions | E8 initial run; 100 % cited sections exist |
| **P3.4 §63 certificate & compliance checker** | Template transcription, auto-fill, rule engine + initial rules, compliance UI | introduced missing BNSS §105 recording → warning shown |
| **P3.5 Dossier** | Typst/WeasyPrint render, manifest, Ed25519 + PAdES signing, QR codes, Fabric registration, dossier builder UI, portal dossier verify | recipient verifies manifest & hashes; warnings visible in PDF |
| **P3.6 Public anchoring** | Foundry contract deploy to Amoy, anchor job, inclusion proofs, portal on-chain proof check, OTS fallback | portal shows ✓ anchored with explorer link |
| **P3.7 Resilience monitor** | Availability/integrity scans, distinct states, recovery with approval, health dashboard, sim scripts | E10 conditions detected separately; recovery audited |
**Phase 3 exit:** end-to-end case scenario works and exported dossier can be verified externally.

### Phase 4 — Copilot & validation (Months 6–7) → *Final report and paper*
| Milestone | Build | Acceptance |
|---|---|---|
| **P4.1 Copilot** | Orchestrator, tools, scope tokens, citations post-verify, injection defences, CopilotPanel (web side panel + mobile sheet), suggested-action buttons | E9: 0 isolation failures; unsupported-claim rate reported |
| **P4.2 Insider-threat alerts** | Feature extraction, Isolation Forest, alerts UI, `sim-insider` | simulated insider flagged with reasons |
| **P4.3 Full evaluation** | E1–E10 (E11 MAY), Caliper runs, figures, tables, limitations | `docs/evaluation/` complete & reproducible |
| **P4.4 Hardening & polish** | Security checklist, performance fixes, accessibility pass, i18n (HI/KN field app), empty/error states, demo video script, final `make demo` | full journeys §3.4 flawless on Android (Flutter) + web (React) |
| **P4.5 Report & paper support** | Architecture diagrams export, API docs, user manual, research paper draft data | — |

---

## 25. Engineering conventions & ADRs
- **ADRs** in `docs/adr/NNN-title.md` (Context · Decision · Consequences · Status). Required for: any deviation from this spec, technology swaps, threshold/target choices, `[VERIFY]` resolutions with assumptions.
- **Commits:** Conventional Commits (`feat(api): …`, `fix(cc): …`, `test(client): …`); small, focused; scopes: `mobile, web, api, ai, cc, anchor, portal, infra, docs, eval`.
- **Branches:** none — work is committed and pushed directly to `main` (changed 2026-12-03 at the team's request). Each milestone's commit message lists its acceptance evidence.
- **Code quality:** TS `strict`, ESLint + Prettier; React: typescript-eslint + react-hooks + jsx-a11y; Dart `flutter_lints` + very_good_analysis style, `dart format`; Python `ruff` + `mypy --strict` (core modules) ; Go `gofmt`, `golangci-lint`.
- **Docs:** each package README (purpose, run, test); public functions documented; OpenAPI descriptions for every endpoint.
- **Spec sync:** when implementation reveals the spec is wrong, update the spec in the same PR + ADR.

---

## 26. Glossary
**BSA** Bharatiya Sakshya Adhiniyam 2023 (evidence law; replaced Indian Evidence Act) · **BNSS** Bharatiya Nagarik Suraksha Sanhita 2023 (criminal procedure; replaced CrPC) · **BNS** Bharatiya Nyaya Sanhita 2023 (penal code; replaced IPC) · **FSL** Forensic Science Laboratory · **PDC** Private Data Collection (Fabric) · **SBE** State-based endorsement · **MSP** Membership Service Provider · **CID** IPFS content identifier · **DEK/KEK** data/key encryption key · **TSA** Time-Stamping Authority (RFC 3161) · **JCS** JSON Canonicalization Scheme (RFC 8785) · **pHash** perceptual hash · **ELA** Error Level Analysis · **SHAP** SHapley Additive exPlanations · **ECE** expected calibration error · **RAG** retrieval-augmented generation · **Derivative** any artefact produced from an original (crop, transcript, keyframe…) · **Truth level** observed / suggested / confirmed.

## 27. References
1. Igonor, Amin & Garg (2026), BlockFECS, *Forensic Sciences* 6(3) 59, doi:10.3390/forensicsci6030059.
2. Dweib, Abu-Amara & Alrammal (2026), Toward Secure and Scalable Digital Evidence Preservation: A Blockchain-Driven Framework, *Blockchains* 4(2) 6, doi:10.3390/blockchains4020006.
3. Nujumudeen et al. (2026), Adaptive blockchain framework for reliable authentication and preservation of digital forensic evidence, *Discover Computing* 29, 158, doi:10.1007/s10791-026-10034-y.
4. Radha Rani et al. (2025), Blockchain Based Framework for Securing Digital Evidence, ICRDICCT'25, SCITEPRESS.
5. Minnah (2026), DeepFake Forensics AI: A Multi-Modal Detection and Blockchain-Anchored Evidence Management Platform, arXiv:2605.29353.
6. Androulaki et al. (2018), Hyperledger Fabric: A Distributed Operating System for Permissioned Blockchains, EuroSys.
7. Government of India — BSA 2023 (Act 47), BNSS 2023 (Act 46), BNS 2023 (Act 45) — official texts via India Code.
8. NIST CFReDS — https://cfreds.nist.gov/ · Digital Corpora — https://digitalcorpora.org/
9. RFC 3161 (Time-Stamp Protocol), RFC 8785 (JCS), RFC 6962 (Merkle tree hashing), RFC 9457 (Problem Details), tus.io protocol.

*Research & legal-use disclaimer: this specification is a project-planning document, not a claim of validated system performance or legal advice. Verify paper details, dataset terms, current statutory provisions and institutional requirements before relying on them.*
