# ADR-005: Evidence write path — encrypted upload quarantine, DEK issuance, status before the ledger

- **Status:** Accepted
- **Date:** 2026-12-04
- **Milestone:** P1.2
- **Spec sections affected:** §8.4, §10.2–10.4, §11.5, §11.8

## Context

P1.2 must deliver "upload → stored encrypted on both backends; DEK never in logs; viewing re-hashes and shows the
Verified seal". The spec fixes the format (LVENC1), the key hierarchy (Vault Transit KEK per case, DEK per object)
and the write path (encrypt → primary → replica → read-back verify → register on ledger). Four details are not
fixed by the spec:

1. Where upload bytes wait between the first tus PATCH and finalization, without ever being plaintext on disk.
2. How the API obtains a DEK it can encrypt with.
3. What the evidence status is after a successful write while the ledger (P1.3) does not exist yet.
4. How long the replica's object-lock retention is.

## Decision

1. **Quarantine encrypted with AES-256-CTR.** Each upload gets a random 256-bit key and IV held only in Redis with
   the upload's TTL (24 h by default). Bytes are written to `UPLOAD_DIR/quarantine/<uploadId>.bin` already
   encrypted. CTR is used (not GCM) because a resumed tus upload must continue at an arbitrary byte offset; the
   quarantine file is not trusted for integrity anyway: finalize re-hashes the plaintext and compares it with the
   SHA-256 the browser declared before upload. If Redis loses the key, the upload is unreadable and must restart.
2. **DEKs via `datakey/wrapped` + `decrypt`**, as the spec states: Vault returns only the wrapped DEK, and the API
   obtains the plaintext through the same `decrypt` call used at access time. Every unwrap is preceded by a
   `KEY_RELEASE` audit event (decision and reason only). The plaintext DEK is zeroised after use.
3. **Status `RECEIVED` + integrity `VERIFIED` + `onLedger: false`.** Evidence becomes `REGISTERED` only when the
   ledger records it (P1.3). The UI states this honestly: "Stored and verified · not yet on ledger".
4. **Replica retention: `S3_LOCK_DAYS`, default 7, GOVERNANCE mode.** This is a development value that keeps the
   local MinIO manageable. It is **not** a legal retention schedule; that needs a decision by the project owner and
   the legal content review before any real deployment.

Also decided in P1.2:

- Finalization runs in-process in the background (BullMQ arrives with the AI jobs); uploads left `FINALIZING` by a
  restart are resumed at boot. Clients poll `GET /uploads/{id}`.
- Reads are verify-then-stream: the whole stored copy is authenticated and re-hashed before the first byte is
  served (two passes), primary first, then the replica. One fully verified copy keeps the evidence `VERIFIED`; the
  failed copy is marked `CORRUPT`. No verifying copy → `MISMATCH` (content blocked) or `UNAVAILABLE`.
- Range requests are not supported yet (the web viewer fetches whole objects with the bearer token).
- Until custody transfers exist (P1.4), nothing is "shared" with another org: forensic analysts and legal
  reviewers see only what the policy grants through membership.

## Consequences

- No plaintext evidence ever touches disk on the server; quarantine and staging files are mode 0600 in a 0700
  directory and deleted after finalization.
- A failed write leaves no Evidence row; objects already written to IPFS or S3 by a failed attempt are orphans.
  Garbage collection of orphans is left to the storage-health work (P2.6).
- Large files cost two full reads on access. Acceptable for the project's evidence sizes; revisit with Range
  support.
