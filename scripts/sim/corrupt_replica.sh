#!/usr/bin/env bash
# Resilience demo (spec §17): flip one byte of the S3 replica of one evidence item (dev only). Only an integrity
# scan can see it (CORRUPT); recovery quarantines the bad object as found and writes a verified copy beside it.
set -euo pipefail
cd "$(dirname "$0")/../.."
[ -n "${1:-}" ] || { echo "usage: $0 LV-EV-YYYY-NNNNNN" >&2; exit 2; }
docker compose -f infra/docker-compose.yml --env-file infra/.env --profile core exec -T api node dist/scripts/sim-storage.js corrupt "$1"
