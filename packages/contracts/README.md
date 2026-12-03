# @lawvault/contracts

Shared, language-neutral contracts.

- `test-vectors/` — **every** crypto implementation (TS `lv-crypto-ts`, Dart `apps/mobile/lib/core/crypto`, Go chaincode,
  Python AI service) must pass these files unchanged (spec §5.2, §21).
  - `sha256.json` — streaming SHA-256 of original bytes, lowercase hex. Large inputs are described by a generator
    (`pattern`: `byte[i] = i % modulus`; `repeat`) instead of committed blobs.
  - `jcs.json` — RFC 8785 canonical JSON: parse `input`, canonicalize, compare bytes with `canonical`.
- `schemas/` — JSON Schemas for capture manifest, ledger events, provenance and dossier manifest (from P1.2/P1.6).

Regenerate vectors (cross-checked against coreutils `sha256sum`; JCS output is cross-checked by the TS tests):

```bash
uv run --no-project --with rfc8785 python packages/contracts/scripts/gen_vectors.py
```
