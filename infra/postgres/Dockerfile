# PostgreSQL 16 + pgvector + PostGIS in one image, multi-arch (amd64/arm64). See ADR-003.
FROM pgvector/pgvector:1.0.0-pg16-bookworm@sha256:074426f828739ebf16d1f67451d784117337662be1b699f255346cfbfbb7f281
RUN apt-get update \
 && apt-get install -y --no-install-recommends postgresql-16-postgis-3 \
 && rm -rf /var/lib/apt/lists/*
COPY initdb/ /docker-entrypoint-initdb.d/
