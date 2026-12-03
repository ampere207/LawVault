# LawVault

**An AI-assisted, blockchain-secured digital evidence management and investigation support system.**
B.E. Final Year Project (2026–27) · Dept. of CS&E, SJCE, JSS Science and Technology University, Mysuru.

> LawVault is an investigation-support system. It can preserve records and surface leads, but it
> cannot by itself prove that evidence was truthful at collection or guarantee legal admissibility.
> AI outputs are leads for human review. Legal references are review aids, not legal advice.

- **Specification (source of truth):** [`docs/lawvault_specs.md`](docs/lawvault_specs.md)
- **How to work in this repo:** [`CLAUDE.md`](CLAUDE.md)
- **Progress:** [`docs/PROGRESS.md`](docs/PROGRESS.md) · **Decisions:** [`docs/adr/`](docs/adr/)

## Layout (spec §7)

| Path                     | What                                                                                               |
| ------------------------ | -------------------------------------------------------------------------------------------------- |
| `apps/web`               | React 19 + TypeScript investigator workspace (Vite, TanStack Router/Query, Tailwind v4, Storybook) |
| `apps/mobile`            | Flutter field app (Android first, then iOS)                                                        |
| `apps/api`               | NestJS API — the only public entry point                                                           |
| `apps/verify-portal`     | Static public QR verification portal                                                               |
| `services/ai`            | Python FastAPI AI service (internal only)                                                          |
| `blockchain/`            | Hyperledger Fabric network + Go chaincode, Solidity anchor contract                                |
| `packages/design-tokens` | "Midnight Ledger" tokens → CSS, Tailwind v4 theme, Dart                                            |
| `packages/contracts`     | Shared JSON schemas and cross-language crypto test vectors                                         |
| `packages/lv-crypto-ts`  | SHA-256 streaming, RFC 8785 JCS (web + portal)                                                     |
| `infra/`                 | Docker Compose stack (profile `core`) and service configs                                          |

## Quick start (WSL / Linux)

```bash
make bootstrap   # install workspace deps, git hooks, generate tokens, create local secrets
make up          # start the core stack and wait until every service is healthy
make web-dev     # React workspace on http://localhost:5173
make storybook   # design-system gallery on http://localhost:6006
make test        # unit tests across packages
```

Mobile builds run from Flutter on Windows against a clone of this repo (see `apps/mobile/README.md`).
