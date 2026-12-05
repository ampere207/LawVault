# LawVault — Viva voce preparation (basic)

> Short, honest answers grounded in what is actually built (Phases 1–2) and measured. Numbers come from
> `docs/evaluation/*.md` and the ADRs in `docs/adr/`. If an examiner pushes past an answer, point to those files.
> Golden rule for the viva: **never overclaim** — say "suggested", "flagged for review", "supports court-readiness".

---

## 1. The project in one minute

**Q1. What is LawVault?**
A digital evidence management and investigation-support system. Evidence is hashed and signed at capture, stored
encrypted off-chain, and every custody event is recorded on a permissioned blockchain (Hyperledger Fabric) shared by
Police, FSL and Court. On top of that, an AI layer suggests links between evidence items and flags possible tampering
— as leads for a human, never as proof.

**Q2. What problem does it solve?**
Two problems: (1) proving evidence was not altered and that custody is complete — paper registers and central
databases can be silently edited; (2) helping investigators see how hundreds of items connect, especially weak links
that strict rule matching misses.

**Q3. What is your base paper and how do you differ?**
BlockFECS (Igonor, Amin & Garg 2026, _Forensic Sciences_ 6(3) 59). It stores evidence metadata on Fabric and uses a
fixed-weight rule (time 0.40, location 0.30, device 0.15, user 0.10) to label pairs Related / Supplementary /
Duplicate / Unrelated. Its weak spot is Supplementary recall (0.17 on its own dataset). We add: a learned, explainable
correlation model; an evidence graph instead of all-pairs; content analysis (OCR, speech, objects); signing at
capture on the phone; offline capture; and public QR verification.

**Q4. Who are the users?**
Field officer (captures), investigator (case lead), forensic analyst (FSL), supervisor/custodian (approvals), legal
reviewer (court), system admin (users/devices — but can never read evidence content: separation of duties).

**Q5. What is the scope note you always mention?**
LawVault is an investigation-support system. It preserves records and surfaces leads, but cannot by itself prove
evidence was truthful at collection or guarantee legal admissibility. AI outputs are leads for human review.

---

## 2. Architecture

**Q6. Explain the architecture.**
Four layers: (1) capture — Flutter field app and React web workspace; (2) trust — NestJS API, Hyperledger Fabric
(3 orgs), private IPFS cluster + MinIO replica, HashiCorp Vault, PostgreSQL; (3) AI — Python FastAPI service and
worker (OCR, Whisper, YOLO, XGBoost correlation, Neo4j graph, tamper screening); (4) outputs — workspace, QR
verify portal. The API is the only public entry point; the AI service is internal only.

**Q7. Why two clients — Flutter and React?**
Each where it is strongest (ADR-001). Flutter for the field: offline queue, hardware-key signing, camera/GPS. React
for the investigator: dense desktop UI — graph, tables, review queues. One design-token file generates both themes,
and both clients are generated from one OpenAPI contract, so they look and behave as one product.

**Q8. Why Hyperledger Fabric and not Ethereum?**
Evidence custody is between known organisations, so we need a permissioned network with identities (MSPs), private
data collections for sensitive fields, endorsement policies and no gas fees. Fabric gives that. A public chain is
only used later for cheap external anchoring.

**Q9. What exactly goes on the blockchain?**
Only IDs, SHA-256 hashes, IPFS content IDs, minimal metadata, custody events and approvals — **never the evidence
file**. Sensitive fields (precise GPS, personal identifiers) go to private data collections or stay off-chain.

**Q10. What is the outbox pattern and why use it?**
A business change and its "submit to ledger" record are written in the same database transaction; a background job
then submits to Fabric and retries idempotently. So the database and ledger can't silently diverge if the network
blips, and a retry never registers the same evidence twice.

**Q11. What is MockLedger?**
A Postgres-backed ledger that enforces the same rules as the chaincode, so developers can work without Fabric
running. Acceptance tests must also pass on real Fabric.

---

## 3. Integrity, storage and cryptography

**Q12. How do you prove a file has not been modified?**
We compute its SHA-256 at capture (on the device) and again on upload, record it on the ledger, and re-hash on every
read. If the bytes change by even one bit, the hash differs and the item is shown as **Mismatch** and escalated —
never overwritten.

**Q13. Why SHA-256? Why "streaming"?**
SHA-256 is collision-resistant and standard in forensics. Streaming means we hash in chunks, so a 2 GB video never
has to fit in memory — on the phone, in the browser (Web Worker) and on the server.

**Q14. What is JCS and why do you need it?**
RFC 8785 JSON Canonicalization: one exact byte form for a JSON object (sorted keys, fixed number format). We sign and
hash JSON manifests; without canonical form, the same data could produce different hashes on different platforms.
Our TS, Dart and Python implementations all pass the same test-vector files.

**Q15. How is evidence stored?**
Encrypted with AES-256-GCM before storage. Each file gets its own data key (DEK), which is wrapped by a per-case key
in Vault — envelope encryption. The ciphertext goes to a private IPFS cluster (replication 2) with a MinIO copy, and
we read it back and re-hash before registering on the ledger.

**Q16. Why IPFS? Does IPFS guarantee availability?**
Content addressing (the CID is derived from the bytes) fits integrity well. No — IPFS alone guarantees neither
availability nor confidentiality; pinning, replication, the MinIO replica, encryption and monitoring do.

**Q17. What does "two keys to the vault" mean?**
Reading content needs both (1) authorization by the policy engine and (2) a policy-checked key release from Vault.
Every key-release decision is audited — the decision, never the key.

**Q18. What does a green "Verified" seal mean?**
That the stored bytes match the hash registered at capture — i.e. unchanged since registration. It does **not** mean
the content is true.

---

## 4. Security and access control

**Q19. How does login work?**
Password (argon2id) plus mandatory TOTP for every role. Then a 15-minute signed access token (EdDSA JWT) and a
rotating refresh token. If an old refresh token is ever reused, we assume it was stolen and revoke the whole session.

**Q20. What is TOTP?**
Time-based one-time password: the server and the authenticator app share a secret; both compute a 6-digit code from
the secret and the current 30-second window. We also reject a code that was already used (replay protection).

**Q21. How is authorization enforced?**
In the API service layer by a single PolicyService (`can(actor, action, resource)`), not only in the UI. The full
role × action matrix is tested exhaustively (hundreds of table-driven tests), and every denial is audited.

**Q22. How is the audit log protected?**
Append-only: a database trigger rejects UPDATE, DELETE and TRUNCATE. Events are hash-chained
(each hash = SHA-256 of the canonical event + previous hash), so any edit breaks the chain; batches are anchored to
the ledger.

**Q23. How do you stop someone approving their own request?**
The two-person rule is in the policy: a supervisor can never decide a request they created, even holding other roles.

**Q24. What about tokens in the browser?**
Access token in memory only (never localStorage). Refresh token in an httpOnly, SameSite=Strict cookie, with a CSRF
token required to refresh. No secrets, tokens, OTPs or keys are ever logged.

---

## 5. Mobile field app

**Q25. What is "secure capture"?**
The phone hashes the photo/video, builds a signed manifest and signs it with a hardware-backed key (Android
Keystore / StrongBox). The server verifies the signature against the device's registered public key, and an RFC 3161
trusted timestamp proves the hash existed at that time.

**Q26. How does offline capture work?**
Captures go into an encrypted local queue; when the phone reconnects, a background job uploads them with a resumable
protocol. The upload is idempotent (device ID + capture ID), so retries never create duplicates.

**Q27. Can device time and GPS be trusted?**
No — they are **claims**. Every time is shown with its source (device, server, TSA, ledger, EXIF, manual) and
uncertainty. Missing GPS is shown as missing, never guessed.

---

## 6. AI, correlation and results

**Q28. What does the correlation engine do?**
For each pair of evidence items it predicts Duplicate / Related / Supplementary / Unrelated using features from time,
place, device, collector, hashes and content (OCR text, plates, objects, perceptual hash), with explicit
"missing-field" flags. Model: XGBoost, isotonic calibration, SHAP reasons for each suggestion.

**Q29. What are your results compared to BlockFECS? (be exact)**
On our synthetic set (14 233 scored pairs, grouped cross-validation by case):

| Model                           | Supplementary P / R / F1 | Macro-F1 |
| ------------------------------- | ------------------------ | -------- |
| BlockFECS rule (re-implemented) | 0.46 / 0.09 / 0.15       | 0.56     |
| Learned (metadata only)         | 0.71 / 0.25 / 0.37       | 0.72     |
| Learned (metadata + content)    | 0.75 / 0.35 / 0.48       | 0.77     |

Supplementary (weak-link) recall rose from 0.09 to 0.35 and macro-F1 from 0.56 to 0.77, with no loss on Duplicate or
Related.

**Q30. Did you meet your success criteria?**
**Not fully, and we say so.** Criteria were fixed before the run (ADR-007): Supplementary recall above baseline —
met; no Duplicate/Related regression — met; Supplementary precision ≥ 0.75 — **missed by a hair (0.7496)**. We
report it as not met rather than moving the threshold afterwards.

**Q31. Why is your dataset synthetic? Isn't that a weakness?**
Yes, it is a limitation. Real labelled correlation datasets don't exist publicly; BlockFECS also used a controlled
dataset. Our generator models Indian scenarios with controlled noise (missing GPS/timestamps, clock skew, jitter),
labels come from how items were generated, and the content signals are simulated. We disclose all differences.

**Q32. Why not just compare all pairs?**
All-pairs grows as N². Our graph uses candidate retrieval (blocks by time window, place, entities, device, pHash)
and Louvain communities. At 2 000 items: ~2 million pairs reduced to ~8 455 candidates (99.6 % reduction) while
retaining ~80 % of true linked pairs (E2). We report the recall loss honestly.

**Q33. What is SHAP and why use it?**
A method that attributes a prediction to each input feature. We turn the top contributions into readable reasons
("4 min apart: +0.21 toward Related", "No GPS on item B — missing"), so an investigator can see why a link was
suggested.

**Q34. What is calibration?**
Making a predicted 0.8 mean "right about 80 % of the time". We use isotonic calibration; expected calibration error
is about 0.006–0.007.

**Q35. How does tamper screening work, and how good is it?**
Rule checks (EXIF time vs capture claim beyond ±5 min, EXIF GPS vs app GPS beyond max(250 m, 3× accuracy), etc.)
plus Error Level Analysis. Honest result (E3): ELA's held-out ROC-AUC is only 0.669 — weak on its own; we keep the
heatmap to help an examiner look, and everything is labelled "flagged for review", never "fake".

**Q36. Is the AI used as evidence?**
No. AI outputs are leads. Each shows model name/version, confidence, reasons and limits, and original files are
never modified — every extracted text, keyframe or crop is a new hashed derivative with its provenance.

**Q37. Which models did you use and why locally?**
faster-whisper (speech), YOLO (objects), Tesseract (OCR, English/Hindi/Kannada), XGBoost. All run locally and are
pinned with SHA-256 in a model registry, so evidence never leaves the system.

---

## 7. Testing and engineering

**Q38. How did you test it?**
Unit tests per package, API end-to-end tests on real Postgres/Redis containers, exhaustive policy-matrix tests,
negative security tests for every sensitive endpoint, chaincode tests for every rejection path, shared crypto test
vectors across languages, Playwright screenshot and accessibility tests, Flutter golden tests.

**Q39. What is an ADR and give an example.**
Architecture Decision Record — documents any deviation from the spec with context and consequences. Example:
ADR-003 (MinIO stopped publishing community images, PostGIS images were amd64-only, so we chose alternatives);
ADR-007 (fixing the correlation operating point before evaluation).

**Q40. What were the hardest problems?**
Keeping ledger and database consistent (outbox), resumable encrypted uploads, cross-platform canonical hashing, and
evaluating honestly without real labelled data.

---

## 8. Limitations and future work (examiners always ask)

**Q41. Main limitations?**
Synthetic evaluation data; ELA is weak; the Supplementary precision target was narrowly missed; on-phone tests of
capture/sync still pending at review time; no production hardening (HSM, Vault HA, TLS everywhere); legal and dossier
features (Phase 3) and the copilot (Phase 4) not built in the reviewed scope.

**Q42. Future work?**
Phase 3: approvals and legal hold, map and tasking, BNS/BNSS/BSA legal search, §63 certificate and compliance
checker, signed dossiers, public anchoring on Polygon. Phase 4: grounded AI copilot, insider-threat detection, full
evaluation with real-world-like data and a usability study.

**Q43. Can blockchain prove the evidence is genuine?**
No. It proves the registered bytes haven't changed since registration and who handled them when. Whether the content
is truthful is for investigators and the court.

**Q44. If an admin edits the database directly, what happens?**
The ledger is authoritative: the DB record no longer matches the ledger, the audit hash chain breaks, and a re-hash
of the file shows the mismatch. Audit tables also reject edits at the database level.

**Q45. What if storage goes down?**
Availability ≠ integrity: an outage, a missing object and a hash mismatch are three different states with different
alerts. Reads fall back to the MinIO replica and are re-hashed before serving.

---

## 9. Quick definitions

- **Hash:** fixed-size fingerprint of data; any change gives a different hash.
- **Chain of custody:** who held the evidence, when, and every hand-off.
- **MSP:** Membership Service Provider — Fabric's identity system per organisation.
- **Chaincode:** Fabric's smart contract (ours is in Go).
- **Endorsement policy:** which orgs must sign a transaction before it's valid.
- **CID:** IPFS content identifier derived from the bytes.
- **Envelope encryption:** data encrypted with a DEK; the DEK encrypted with a master key (KEK) in Vault.
- **RFC 3161 TSA:** trusted timestamp authority — proves a hash existed at a time, independent of device clock.
- **Idempotent:** doing it twice has the same effect as once.
- **Macro-F1:** average F1 across classes, so rare classes count equally.
- **BNS / BNSS / BSA:** India's 2023 penal code, criminal procedure code and evidence act (replacing IPC, CrPC, IEA).
- **BSA §63:** the certificate regime for admissibility of electronic records (Phase 3 scope).
