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
      -e "s|^MFA_SECRET_KEY=CHANGE_ME|MFA_SECRET_KEY=$(openssl rand -base64 32)|" \
      -e "s|^AI_SERVICE_TOKEN=CHANGE_ME|AI_SERVICE_TOKEN=$(rand 32)|" \
      -e "s|^SEED_PASSWORD=CHANGE_ME|SEED_PASSWORD=dev-$(rand 12)|" \
      infra/.env.example > infra/.env
  chmod 600 infra/.env
  if grep -qE '^[A-Z_]+=.*CHANGE_ME' infra/.env; then echo "bootstrap-env: unreplaced CHANGE_ME in infra/.env" >&2; exit 1; fi
  echo "created infra/.env (dev secrets, git-ignored)"
else
  # Backfill variables added to .env.example after this .env was created (never overwrites existing values).
  added=()
  while IFS= read -r line; do
    key=${line%%=*}
    grep -q "^${key}=" infra/.env && continue
    case "$key" in
      MFA_SECRET_KEY) line="MFA_SECRET_KEY=$(openssl rand -base64 32)" ;;
      SEED_PASSWORD) line="SEED_PASSWORD=dev-$(rand 12)" ;;
      AI_SERVICE_TOKEN) line="AI_SERVICE_TOKEN=$(rand 32)" ;;
      *) [[ "$line" == *CHANGE_ME* ]] && { echo "bootstrap-env: no generator for new $key" >&2; exit 1; } ;;
    esac
    printf '%s\n' "$line" >> infra/.env
    added+=("$key")
  done < <(grep -E '^[A-Z_]+=' infra/.env.example)
  if ((${#added[@]})); then echo "infra/.env: added ${added[*]}"; else echo "infra/.env exists — up to date"; fi
fi

# Ed25519 signing key for access tokens (paths only in .env; key never printed).
mkdir -p infra/.data/keys && chmod 700 infra/.data/keys
mkdir -p infra/.data/fabric infra/.data/tsa && chmod 700 infra/.data/fabric
if [[ ! -f infra/.data/keys/qr-ed25519.pem ]]; then
  (umask 077 && openssl genpkey -algorithm ed25519 -out infra/.data/keys/qr-ed25519.pem)
  echo "created infra/.data/keys/qr-ed25519.pem (git-ignored)"
fi
if [[ ! -f infra/.data/keys/scope-ed25519.pem ]]; then
  (umask 077 && openssl genpkey -algorithm ed25519 -out infra/.data/keys/scope-ed25519.pem)
  echo "created infra/.data/keys/scope-ed25519.pem (git-ignored)"
fi
if [[ ! -f infra/.data/keys/jwt-ed25519.pem ]]; then
  (umask 077 && openssl genpkey -algorithm ed25519 -out infra/.data/keys/jwt-ed25519.pem)
  echo "created infra/.data/keys/jwt-ed25519.pem (git-ignored)"
fi

if [[ ! -f infra/ipfs/swarm.key ]]; then
  printf '/key/swarm/psk/1.0.0/\n/base16/\n%s\n' "$(rand 32)" > infra/ipfs/swarm.key
  chmod 644 infra/ipfs/swarm.key
  echo "created infra/ipfs/swarm.key (private IPFS network, git-ignored)"
else
  echo "infra/ipfs/swarm.key exists — left unchanged"
fi
