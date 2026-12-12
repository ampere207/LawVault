#!/usr/bin/env bash
# Dev TLS (open work plan step 6): export the dev proxy's local CA root, check HTTPS works with it, and print the
# steps to trust it. DEV ONLY. Trusting a CA lets whoever holds its key impersonate any site to that device; the
# key stays in infra/.data/caddy (never committed). Remove the trust when the demo is over.
set -euo pipefail
cd "$(dirname "$0")/.."

COMPOSE=(docker compose -f infra/docker-compose.yml --env-file infra/.env --profile core)
PORT="${TLS_PORT:-8443}"
OUT=infra/.data/tls
ROOT="$OUT/lawvault-dev-root.crt"
mkdir -p "$OUT"

if ! "${COMPOSE[@]}" ps --status running --services | grep -qx tls; then
  echo "The tls service is not running: run 'make up' first." >&2
  exit 1
fi
# Caddy creates its CA on first start; read the public root from inside the container (the key never leaves it).
for _ in $(seq 1 20); do
  if "${COMPOSE[@]}" exec -T tls cat /data/caddy/pki/authorities/local/root.crt >"$ROOT.tmp" 2>/dev/null &&
    [ -s "$ROOT.tmp" ]; then break; fi
  sleep 1
done
[ -s "$ROOT.tmp" ] || { echo "Caddy has not created its local CA yet; retry in a few seconds." >&2; exit 1; }
mv "$ROOT.tmp" "$ROOT"
base64 -w0 "$ROOT" >"$OUT/dev-ca.b64"

FP=$(openssl x509 -in "$ROOT" -noout -fingerprint -sha256 | cut -d= -f2)
SUBJECT=$(openssl x509 -in "$ROOT" -noout -subject | sed 's/^subject=//')
CN=$(openssl x509 -in "$ROOT" -noout -subject -nameopt multiline | sed -n 's/^ *commonName *= *//p')
UNTIL=$(openssl x509 -in "$ROOT" -noout -enddate | cut -d= -f2)

# Self-check: the API answers over HTTPS with this root and nothing else, and no HSTS header is sent in dev.
HEADERS=$(curl -sS -4 --cacert "$ROOT" -D - -o /dev/null "https://localhost:$PORT/api/v1/health")
STATUS=$(printf '%s' "$HEADERS" | head -1 | tr -d '\r')
if printf '%s' "$HEADERS" | grep -qi '^strict-transport-security'; then
  echo "FAIL: HSTS header present in dev" >&2
  exit 1
fi
WEB=$(curl -sS -4 --cacert "$ROOT" -o /dev/null -w '%{http_code}' "https://localhost:$PORT/")

WIN_ROOT=$(wslpath -w "$PWD/$ROOT" 2>/dev/null || echo "$PWD/$ROOT")
WIN_B64=$(wslpath -w "$PWD/$OUT/dev-ca.b64" 2>/dev/null || echo "$PWD/$OUT/dev-ca.b64")
cat <<EOF

Dev TLS CA (local, dev only)
  Subject      $SUBJECT
  Valid until  $UNTIL
  SHA-256      $FP
  File         $ROOT

Check over HTTPS (port $PORT): API health -> ${STATUS:-no answer}; web app -> $WEB$([ "$WEB" = 404 ] && echo ' (build it: pnpm --filter @lawvault/web build)'); HSTS: off.

Trust it only on your own dev devices, and compare the SHA-256 above before you do.

  Windows (current user only; run it yourself in PowerShell; Edge and Chrome use this store):
    certutil -user -addstore Root "$WIN_ROOT"
  Remove later:
    certutil -user -delstore Root "$CN"

  Firefox: Settings > Privacy & Security > Certificates > View Certificates > Authorities > Import.

  Android phone browser (for the verify portal): copy the .crt to the phone, then Settings > Security >
  Encryption & credentials > Install a certificate > CA certificate. Remove it there after the demo.

  LawVault app (dev build): Dart does not use the phone's user CAs, so build the APK with the CA and the HTTPS URL:
    flutter build apk --debug -t lib/main_dev.dart \`
      --dart-define=API_BASE_URL=https://${LV_TLS_IP:-192.168.137.1}:$PORT/api/v1 \`
      --dart-define=DEV_CA_PEM_B64=\$(Get-Content "$WIN_B64")
  Phone over the hotspot: forward port $PORT the same way as 3000 (netsh portproxy + firewall rule).

The phone reaches the proxy by IP ${LV_TLS_IP:-192.168.137.1} (LV_TLS_IP in infra/.env if the hotspot address differs; then
'make up' again). Certificates are short-lived and renewed by Caddy; the root stays the same until infra/.data/caddy
is deleted.
EOF
