# @lawvault/lv-crypto-ts

Crypto helpers shared by the web workspace and the verify portal (spec §5.2, §10.1).

| Export                                                                      | Status                                          |
| --------------------------------------------------------------------------- | ----------------------------------------------- |
| `sha256Hex(bytes \| ReadableStream \| AsyncIterable, {onProgress, signal})` | ✅ streaming SHA-256 (hash-wasm), lowercase hex |
| `canonicalize(value)` / `canonicalBytes(value)`                             | ✅ RFC 8785 JCS                                 |
| `hashesEqual(a, b)`                                                         | ✅                                              |
| `verifyMerkleProof(proof)`                                                  | stub — P1.5 / P3.6                              |
| `parseQrToken(raw)`                                                         | stub — P1.5                                     |

`pnpm test` runs every vector in `packages/contracts/test-vectors/`. In the browser, large files are hashed in a
Web Worker (`apps/web/src/lib/workers/hash.worker.ts`, P1.2) via `File.stream()`.
