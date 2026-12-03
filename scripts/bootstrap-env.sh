#!/usr/bin/env bash
# Creates infra/.env and infra/ipfs/swarm.key with random dev-only secrets. Idempotent: never overwrites.
# Prints file paths only — never the secrets themselves (CLAUDE.md §2).
set -euo pipefail
cd "$(dirname "$0")/.."

rand() { openssl rand -hex "${1:-24}"; }

if [[ ! -f infra/.env ]]; then
  pg=$(rand 18)
  sed -e "s|^POSTGRES_PASSWORD=CHANGE_ME|POSTGRES_PASSWORD=${pg}|" \
      -e "s|^DATABASE_URL=postgresql://lawvault:CHANGE_ME@|DATABASE_URL=postgresql://lawvault:${pg}@|" \
      -e "s|^VAULT_TOKEN=CHANGE_ME|VAULT_TOKEN=dev-$(rand 16)|" \
      -e "s|^CLUSTER_SECRET=CHANGE_ME|CLUSTER_SECRET=$(rand 32)|" \
      -e "s|^S3_SECRET=CHANGE_ME|S3_SECRET=$(rand 20)|" \
      -e "s|^NEO4J_PASSWORD=CHANGE_ME|NEO4J_PASSWORD=$(rand 16)|" \
      infra/.env.example > infra/.env
  chmod 600 infra/.env
  if grep -qE '^[A-Z_]+=.*CHANGE_ME' infra/.env; then echo "bootstrap-env: unreplaced CHANGE_ME in infra/.env" >&2; exit 1; fi
  echo "created infra/.env (dev secrets, git-ignored)"
else
  echo "infra/.env exists — left unchanged"
fi

if [[ ! -f infra/ipfs/swarm.key ]]; then
  printf '/key/swarm/psk/1.0.0/\n/base16/\n%s\n' "$(rand 32)" > infra/ipfs/swarm.key
  chmod 644 infra/ipfs/swarm.key
  echo "created infra/ipfs/swarm.key (private IPFS network, git-ignored)"
else
  echo "infra/ipfs/swarm.key exists — left unchanged"
fi
