#!/bin/sh
# Dev Vault with persistent file storage. On first start: initialise with one unseal key and keep the unseal key
# and root token in /vault/secrets/unseal.env (infra/.data/vault on the host, git-ignored, mode 600). On every
# start: unseal, enable Transit, write the API policy and make sure the API's token (LV_API_TOKEN, the
# VAULT_TOKEN from infra/.env) exists and is renewed. Nothing secret is printed.
set -eu

export VAULT_ADDR=http://127.0.0.1:8200
SECRETS=/vault/secrets/unseal.env

vault server -config=/vault/config/lawvault.hcl &
pid=$!
trap 'kill -TERM "$pid" 2>/dev/null; wait "$pid"' TERM INT

# `vault status` exits 0 when unsealed, 2 when sealed and 1 when the server is not answering yet.
rc=1
for _ in $(seq 1 60); do
  kill -0 "$pid" 2>/dev/null || break
  rc=0
  vault status >/dev/null 2>&1 || rc=$?
  [ "$rc" -ne 1 ] && break
  sleep 1
done
[ "$rc" -eq 1 ] && { echo "vault-init: server did not start" >&2; exit 1; }

umask 077
if vault status -format=json 2>/dev/null | grep -q '"initialized": false'; then
  # Never initialise unless the unseal key can be kept: a lost key locks the store for good.
  : >"$SECRETS.tmp" || { echo "vault-init: cannot write to /vault/secrets; not initialising" >&2; exit 1; }
  rm -f "$SECRETS.tmp"
  out=$(vault operator init -key-shares=1 -key-threshold=1)
  key=$(printf '%s\n' "$out" | awk -F': ' '/^Unseal Key 1/ {print $2}')
  root=$(printf '%s\n' "$out" | awk -F': ' '/^Initial Root Token/ {print $2}')
  [ -n "$key" ] && [ -n "$root" ] || { echo "vault-init: could not read init output" >&2; exit 1; }
  printf 'UNSEAL_KEY=%s\nROOT_TOKEN=%s\n' "$key" "$root" >"$SECRETS"
  # Owned by the host user (readable only by them), so it can be backed up or removed without root.
  chown "${LV_HOST_UID:-1000}" "$SECRETS"
  unset out key root
  echo "vault-init: initialised (unseal key and root token stored in infra/.data/vault)"
fi

[ -r "$SECRETS" ] || { echo "vault-init: $SECRETS missing; Vault cannot be unsealed" >&2; exit 1; }
# shellcheck disable=SC1090
. "$SECRETS"
vault operator unseal "$UNSEAL_KEY" >/dev/null
export VAULT_TOKEN="$ROOT_TOKEN"

vault secrets list -format=json | grep -q '"transit/"' || vault secrets enable transit >/dev/null
vault policy write lawvault-api /vault/config/lawvault-api.hcl >/dev/null
# A periodic token never expires while it is renewed; every start renews it.
if vault token lookup "$LV_API_TOKEN" >/dev/null 2>&1; then
  vault token renew "$LV_API_TOKEN" >/dev/null
else
  vault token create -id="$LV_API_TOKEN" -policy=lawvault-api -orphan -period=768h \
    -display-name=lawvault-api >/dev/null
fi
unset VAULT_TOKEN ROOT_TOKEN UNSEAL_KEY LV_API_TOKEN
echo "vault-init: unsealed; API token ready"

wait "$pid"
