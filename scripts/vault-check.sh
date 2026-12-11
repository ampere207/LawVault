#!/usr/bin/env bash
# `make vault-check`: proves case keys survive a Vault restart and that the API's token can do nothing but
# per-case Transit (spec §10.3). Uses a fixed synthetic case key; prints no secret. Restarts the vault container.
set -euo pipefail
cd "$(dirname "$0")/.."
TOKEN=$(grep -E '^VAULT_TOKEN=' infra/.env | cut -d= -f2-)
V=http://127.0.0.1:8200/v1
H=(-H "X-Vault-Token: $TOKEN" -H 'Content-Type: application/json')
CASE=case-00000000-0000-4000-8000-0000000ae5e5
code() { curl -s -o /dev/null -w '%{http_code}' "${H[@]}" "$@"; }
echo "create key: $(code -X POST -d '{"type":"aes256-gcm96","exportable":false}' $V/transit/keys/$CASE)"
WRAPPED=$(curl -s "${H[@]}" -X POST -d '{"bits":256}' $V/transit/datakey/wrapped/$CASE | python3 -c 'import json,sys; print(json.load(sys.stdin)["data"]["ciphertext"])')
P1=$(curl -s "${H[@]}" -X POST -d "{\"ciphertext\":\"$WRAPPED\"}" $V/transit/decrypt/$CASE | python3 -c 'import json,sys,hashlib; print(hashlib.sha256(json.load(sys.stdin)["data"]["plaintext"].encode()).hexdigest())')
docker restart lawvault-vault-1 >/dev/null
for _ in $(seq 1 60); do docker exec lawvault-vault-1 vault status >/dev/null 2>&1 && break; sleep 1; done
P2=$(curl -s "${H[@]}" -X POST -d "{\"ciphertext\":\"$WRAPPED\"}" $V/transit/decrypt/$CASE | python3 -c 'import json,sys,hashlib; print(hashlib.sha256(json.load(sys.stdin)["data"]["plaintext"].encode()).hexdigest())')
[ "$P1" = "$P2" ] && echo "after restart: same data key decrypted (sha256 of key matches)" || { echo "MISMATCH"; exit 1; }
echo "policy, must be 403: read secret/ $(code $V/secret/data/x) · export key $(code $V/transit/export/encryption-key/$CASE) · delete key $(code -X DELETE $V/transit/keys/$CASE) · new mount $(code -X POST -d '{"type":"kv"}' $V/sys/mounts/kv2) · token create $(code -X POST -d '{}' $V/auth/token/create)"
docker logs --since 1m lawvault-vault-1 2>&1 | grep vault-init
