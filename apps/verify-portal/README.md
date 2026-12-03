# verify-portal

Public, login-free static site (Vite + TypeScript, no framework) reached by scanning a dossier or evidence QR code. It re-hashes a dropped file in the browser with `packages/lv-crypto-ts` and compares it with the ledger record (and later the public anchor). Spec §15.4.

**Status:** P1.5 ledger-only verification. `make verify-dev` → http://localhost:4174 (proxies `/api` to the API). Extended in P3.5/P3.6.
