#!/usr/bin/env bash
# Resilience demo (spec §17): delete the S3 replica object of one evidence item (dev only). The monitor must report
# it MISSING; recovery restores it from the verified IPFS copy under a new object key.
set -euo pipefail
cd "$(dirname "$0")/../.."
[ -n "${1:-}" ] || { echo "usage: $0 LV-EV-YYYY-NNNNNN" >&2; exit 2; }
docker compose -f infra/docker-compose.yml --env-file infra/.env --profile core exec -T api node dist/scripts/sim-storage.js missing "$1"
