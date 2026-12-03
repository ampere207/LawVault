#!/usr/bin/env bash
# Verify an evidence item's stored RFC 3161 token with openssl against the dev TSA CA (no API involved).
set -euo pipefail
code="$1"
cd "$(dirname "$0")/.."
set -a; . ./infra/.env; set +a
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
q() { docker exec -i lawvault-postgres-1 psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Atq -v code="$code" "$@"; }
sha=$(q <<<'SELECT sha256 FROM "Evidence" WHERE code = :'"'"'code'"'"';')
[ -n "$sha" ] || { echo "no evidence $code" >&2; exit 1; }
q <<<'SELECT encode(t."tokenDer", '"'"'hex'"'"') FROM "TsaToken" t JOIN "Evidence" e ON e.id = t."evidenceId" WHERE e.code = :'"'"'code'"'"';' | xxd -r -p > "$tmp/token.der"
[ -s "$tmp/token.der" ] || { echo "$code has no TSA token" >&2; exit 1; }
echo "$code sha256 $sha"
openssl ts -reply -token_in -in "$tmp/token.der" -token_out -text 2>/dev/null | grep -E "Time stamp|TSA:|Hash Algorithm" || true
openssl ts -verify -digest "$sha" -token_in -in "$tmp/token.der" -CAfile infra/.data/tsa/ca.pem -untrusted infra/.data/tsa/tsa.pem 2>/dev/null
