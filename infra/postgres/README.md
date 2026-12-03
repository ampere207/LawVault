# postgres

Custom image: `pgvector/pgvector:0.8.7-pg16-bookworm` + `postgresql-16-postgis-3` (ADR-003 — the official
`postgis/postgis` images are amd64-only). `initdb/` enables `postgis`, `vector` and `pgcrypto` on first start.
