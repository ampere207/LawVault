# PostgreSQL 16 + pgvector + PostGIS in one image, multi-arch (amd64/arm64). See ADR-003.
FROM pgvector/pgvector:0.8.7-pg16-bookworm
RUN apt-get update \
 && apt-get install -y --no-install-recommends postgresql-16-postgis-3 \
 && rm -rf /var/lib/apt/lists/*
COPY initdb/ /docker-entrypoint-initdb.d/
