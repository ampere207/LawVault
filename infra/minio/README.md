# minio

S3 replica store (spec §10.4) using `cgr.dev/chainguard/minio:latest-dev` (ADR-003; MinIO no longer publishes
community images). The `lawvault-replica` bucket with versioning + object lock is created by the API's
`S3Storage` adapter in P1.2.
