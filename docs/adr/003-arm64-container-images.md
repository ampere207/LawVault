# ADR-003: Container images for an arm64 dev host — custom Postgres image, MinIO replacement image

- **Status:** Accepted
- **Date:** 2026-12-03
- **Milestone:** P1.0
- **Spec sections affected:** §5.1 (ORM/DB, Off-chain storage rows), §10.4, §23.2

## Context

The development host is arm64 (Windows on ARM → WSL2 Ubuntu arm64). Checked on Docker Hub on 2026-12-03:

1. **`postgis/postgis`** tags for PG16 (`16-3.7`, `16-3.6`, …) are published for **amd64 only**.
   `pgvector/pgvector:0.8.7-pg16-bookworm` is multi-arch (amd64 + arm64). The spec needs PG16 + PostGIS +
   pgvector in one database.
2. **MinIO** stopped publishing community Docker images and binaries in October 2025, and the upstream
   repository was later archived (reports differ on exact dates). Docker Hub `minio/minio` returned no tags for
   us. Spec §10.4 relies on MinIO **bucket versioning + object lock (governance mode)** for the replica.
   Sources:
   [It's FOSS](https://itsfoss.com/news/minio-moves-away-from-open-source/),
   [glukhov.org](https://glukhov.org/data-infrastructure/object-storage/minio-dead/),
   [Chainguard](https://www.chainguard.dev/unchained/secure-and-free-minio-chainguard-containers).

## Decision

- **Postgres:** build `infra/postgres/Dockerfile` = `pgvector/pgvector:0.8.7-pg16-bookworm` +
  `postgresql-16-postgis-3` from the PGDG apt repository already configured in that image. Extensions
  `postgis` and `vector` are created by an init script.
- **S3 replica:** keep MinIO semantics via the free multi-arch image **`cgr.dev/chainguard/minio`** (built from
  the AGPLv3 source by Chainguard). The replica is behind `StoragePort` (`S3Storage`), so a later swap to another
  S3-compatible store (SeaweedFS, Garage) only touches config and possibly the object-lock setup.
- Verified 2026-12-03: `cgr.dev/chainguard/minio:latest` is published for amd64 and arm64. The `minio-client`
  (`mc`) image is **not** in the free tier, so the replica bucket (`lawvault-replica`, versioning + object lock)
  is created by the API's `S3Storage` adapter on startup via the S3 API (P1.2), not by an `mc` init container.
- The free Chainguard tier only offers the `latest` tag; for the demo build we pin by **digest** (spec §20.2) and
  record it in PROGRESS.md.

## Consequences

- One extra image build on first `make up` (small: apt install on top of the pgvector image).
- MinIO receives no upstream community fixes; acceptable for a local, non-internet-exposed dev/demo replica.
  Not a production recommendation (stated in the report).
- If Chainguard stops the free image, fall back to SeaweedFS S3 (verify object-lock support before switching).

## Alternatives considered

- `postgis/postgis` under QEMU emulation — slow, and amd64 emulation in WSL arm64 is unreliable.
- Separate Postgres containers for PostGIS and pgvector — breaks the "one relational store" design (§5.1).
- Garage / SeaweedFS now — viable, but object-lock/versioning parity with spec §10.4 is unverified; MinIO keeps
  the spec unchanged.
