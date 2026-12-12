# Threat model (STRIDE)

This expands spec §20.1. Each threat lists the attack, what LawVault does about it and where, and what risk
remains. Scope: the development and demo deployment in this repository. It is not a production hardening guide,
which would add TLS, a CA-issued Fabric PKI, a multi-share Vault unseal and hosted monitoring.

## Assets

| Asset                                 | Where it lives                                                                         | Why it matters                                                             |
| ------------------------------------- | -------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| Evidence content                      | Encrypted (AES-256-GCM, a DEK per file) on private IPFS and a MinIO replica            | Disclosure harms investigations and people; changing it destroys its value |
| Content keys                          | DEKs wrapped by per-case Vault Transit keys                                            | Whoever holds them can read content                                        |
| Fingerprints, custody and approvals   | Fabric ledger (authoritative), mirrored in Postgres                                    | The basis of every integrity and custody claim                             |
| Audit log                             | Postgres, append-only and hash-chained                                                 | Accountability and insider detection                                       |
| Precise location and personal details | Postgres only, never on the ledger                                                     | Privacy (spec §4.2)                                                        |
| Identities                            | Passwords (argon2), TOTP secrets, refresh tokens, device keys in phone secure hardware | Spoofing                                                                   |

## Trust boundaries

1. **Phone ↔ API:** untrusted network, and a phone that may be lost or rooted.
2. **Browser ↔ API:** the web app is same-origin; the verify portal is public with no login.
3. **API ↔ Vault, IPFS, MinIO, Postgres, Redis, Neo4j:** the internal network, all bound to loopback in dev.
4. **API ↔ AI service:** internal, behind a service token plus a per-request signed scope token.
5. **API ↔ Fabric:** MSP identities per organisation.
6. **API ↔ Polygon Amoy and the TSA:** public third parties; they see only hashes and Merkle roots.
7. **Evidence text ↔ copilot:** evidence content is untrusted input to the language model.

## STRIDE

### Spoofing

| Attack                          | Mitigation (where)                                                                                                                                                             | Residual risk                                                                                                                                                      |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Stolen password                 | TOTP second factor; rate limit of 10 per minute on sign-in and MFA; lockout after failed attempts (`modules/auth`)                                                             | A phished TOTP code works once, within its window                                                                                                                  |
| Stolen refresh token            | Rotation with reuse detection, revocation on sign-out or suspension; web tokens in memory only, refresh in an httpOnly first-party cookie                                      | A token stolen from an unlocked phone works until it is revoked                                                                                                    |
| Fake device submitting captures | Hardware-backed key enrolled with a one-time code; the ledger device registry; each capture manifest signed and checked (`modules/capture`); revocation refuses later captures | Android attestation chains are checked for internal consistency only, not against Google's roots (spec `[VERIFY]`). Software keys are accepted outside production. |
| Forged AI-service call          | Shared service token plus an Ed25519 scope token (audience, case IDs, 5-minute expiry) re-checked against policy on every tool call                                            | Anyone with the service token on the internal network can call internal endpoints, but not the copilot tools                                                       |

### Tampering

| Attack                                    | Mitigation (where)                                                                                                                                                         | Residual risk                                                                                         |
| ----------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| Swapping a stored file                    | SHA-256 registered on the ledger at ingest, re-hashed on every read and by the integrity scan; mismatch blocks content and raises a CRITICAL alert (`sim-tamper`, E5, E10) | Detection, not prevention: a swap is caught, not stopped                                              |
| Editing custody or audit rows in Postgres | DB triggers refuse UPDATE and DELETE; the ledger is authoritative; the reconcile job compares Postgres with the ledger (`alert-rules.service.ts`)                          | A DB superuser can drop the triggers. The ledger and anchors still show the change.                   |
| Rewriting ledger history                  | Raft ordering across three organisations' peers; Merkle roots of custody events and dossiers anchored on Polygon Amoy (`modules/anchoring`)                                | Dev identities come from `cryptogen`, so one host holds every organisation's keys. Amoy is a testnet. |
| Altering a dossier after export           | Dossier hash registered and anchored; the portal re-hashes in the browser                                                                                                  | —                                                                                                     |
| Changing an original during analysis      | Transforms create derivatives with `DERIVED_FROM` and provenance; originals are never rewritten                                                                            | —                                                                                                     |

### Repudiation

| Attack                  | Mitigation (where)                                                                                                       | Residual risk                                                                                                |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------ |
| "I never opened it"     | Every content view and key release is audited with request ID, actor and reason; downloads and exports are ledger events | Audit-batch roots are not yet anchored (planned), so audit integrity rests on the hash chain and DB triggers |
| "I didn't approve that" | Approvals are ledger records with approver identity; the requester can't approve their own request                       | —                                                                                                            |

### Information disclosure

| Attack                              | Mitigation (where)                                                                                                                                                       | Residual risk                                                                      |
| ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------- |
| Compromised storage node            | Only ciphertext is stored; the keys are in Vault                                                                                                                         | —                                                                                  |
| Reading another case (IDOR)         | PolicyService on every resource load; negative tests in the policy matrix and E6 (115 checks, 0 bypasses)                                                                | —                                                                                  |
| Content opened without need         | Content needs access authorisation and a policy-checked key release; sealed items need the viewer's own approved request; insider-threat scoring raises alerts           | Revocation cannot erase plaintext already downloaded (said in the UI)              |
| Evidence sent to an external LLM    | Local Ollama by default; the external provider only with `ALLOW_EXTERNAL_LLM`, after redaction; the badge says which engine answered                                     | Redaction is pattern-based and can miss identifiers                                |
| Secrets in logs                     | pino redaction list, tested; audit and alerts hold IDs and counts only                                                                                                   | —                                                                                  |
| Evidence rendered as active content | Content is served with its declared type, `nosniff` and `CSP default-src 'none'; sandbox`; the web app never injects HTML; the ingest type check flags mislabelled files | —                                                                                  |
| Network sniffing                    | All ports bound to loopback in dev                                                                                                                                       | No TLS in dev. The phone demo over the hotspot is plain HTTP on a private network. |

### Denial of service

| Attack                     | Mitigation (where)                                                                                                   | Residual risk                                                          |
| -------------------------- | -------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| Upload flood or huge files | `UPLOAD_MAX_BYTES`, authenticated uploads only, auth rate limits                                                     | No per-user upload quota                                               |
| Storage outage             | IPFS primary plus a MinIO replica; reads fall back; outage, missing and corrupt are separate states and alerts (E10) | Both stores down means no content (integrity facts stay on the ledger) |
| Ledger outage              | Outbox queues writes and retries idempotently; the UI says "Not yet on ledger"                                       | —                                                                      |

### Elevation of privilege

| Attack                                          | Mitigation (where)                                                                                                                                                                                                          | Residual risk                                                                        |
| ----------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| Calling an endpoint the UI hides                | Authorisation in the API service layer (`policy.ts`), never only in the UI; the policy matrix tests every action for every role                                                                                             | —                                                                                    |
| Prompt injection through OCR or transcript text | The copilot is read-only; records are wrapped as untrusted data; actions come only from a whitelist, are case-scoped and need the user's confirmation; post-verification drops uncited sentences (E9: 0 isolation failures) | A model can still be misled into a wrong summary. Answers are leads, marked as such. |
| Approving your own request                      | Two-person rule in the chaincode and the API (DISPOSITION needs two)                                                                                                                                                        | —                                                                                    |

### Insider misuse

Supervisors and administrators are trusted but watched:

- per-user daily features scored by an IsolationForest (P4.2, `sim-insider`);
- deny-burst alerts;
- sealed access only through a recorded request;
- watermarked previews (planned) that name the viewer.

An insider who stays within normal patterns is not flagged.

## Open items

1. Google attestation roots (`[VERIFY]`; they must come from Google's published list).
2. Anchor the audit-batch roots.
3. Watermarked previews.
4. TLS for any deployment beyond loopback.
5. A CA-issued Fabric PKI with separate organisation hosts.
6. A multi-share Vault unseal and auto-unseal.
7. Per-user upload quotas.
