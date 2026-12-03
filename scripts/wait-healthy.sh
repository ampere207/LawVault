#!/usr/bin/env bash
# Wait (up to 2 min) until a container reports healthy.
set -euo pipefail
for _ in $(seq 1 60); do
  [ "$(docker inspect -f '{{.State.Health.Status}}' "$1")" = healthy ] && exit 0
  sleep 2
done
echo "$1 did not become healthy" >&2
exit 1
