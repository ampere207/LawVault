#!/usr/bin/env bash
# Resilience demo (spec §17): stop or start both private IPFS (Kubo) nodes. While stopped, the monitor must report
# the IPFS copies as UNAVAILABLE (an outage), never as MISSING or CORRUPT, and reads fall back to the replica.
set -euo pipefail
cd "$(dirname "$0")/../.."
case "${1:-stop}" in
  stop) docker compose -f infra/docker-compose.yml --env-file infra/.env --profile core stop ipfs0 ipfs1
        echo "$(date -u +%FT%TZ) IPFS nodes stopped; end with: make sim-outage-end" ;;
  start) docker compose -f infra/docker-compose.yml --env-file infra/.env --profile core start ipfs0 ipfs1
        echo "$(date -u +%FT%TZ) IPFS nodes started" ;;
  *) echo "usage: $0 stop|start" >&2; exit 2 ;;
esac
