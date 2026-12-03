# verify-portal

Public, login-free static site (Vite + TypeScript, no framework) reached by scanning a dossier or evidence QR code. It re-hashes a dropped file in the browser with `packages/lv-crypto-ts` and compares it with the ledger record (and later the public anchor). Spec §15.4.

**Status:** empty — built in P1.5 (ledger-only QR verification), extended in P3.5/P3.6.
