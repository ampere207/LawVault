#!/usr/bin/env bash
# `make ollama-up` (also run by `make up`): starts the user-local Ollama in the background when it is installed
# and not already answering, so the copilot uses the local model after a WSL restart. No sudo, no system service.
# Without Ollama the copilot falls back to its extractive engine, so a missing install is not an error.
set -uo pipefail
cd "$(dirname "$0")/.."

BIN=${OLLAMA_BIN:-$HOME/.local/ollama/bin/ollama}
command -v "$BIN" >/dev/null 2>&1 || BIN=$(command -v ollama || true)
PORT=${OLLAMA_PORT:-11434}
URL=http://127.0.0.1:$PORT
MODEL=$(grep -E '^OLLAMA_MODEL=' infra/.env 2>/dev/null | cut -d= -f2- || true)

if curl -sf -m 2 "$URL/api/version" >/dev/null; then
  echo "ollama: already running"
elif [ -z "$BIN" ] || [ ! -x "$BIN" ]; then
  echo "ollama: not installed; the copilot will use its extractive engine"
  exit 0
else
  mkdir -p "$HOME/.local/ollama"
  # 0.0.0.0 so the llm-gw container can reach it through host.docker.internal (only TCP 11434 is forwarded).
  OLLAMA_HOST=0.0.0.0:$PORT nohup "$BIN" serve >>"$HOME/.local/ollama/serve.log" 2>&1 &
  disown || true
  for _ in $(seq 1 30); do
    curl -sf -m 2 "$URL/api/version" >/dev/null && break
    sleep 1
  done
  if curl -sf -m 2 "$URL/api/version" >/dev/null; then
    echo "ollama: started (log: ~/.local/ollama/serve.log)"
  else
    echo "ollama: did not start; see ~/.local/ollama/serve.log (the copilot falls back to extractive)"
    exit 0
  fi
fi

if [ -n "$MODEL" ]; then
  if curl -sf -m 5 "$URL/api/tags" | grep -q "\"name\":\"$MODEL\""; then
    echo "ollama: model $MODEL present"
  else
    echo "ollama: model $MODEL not pulled; run: $BIN pull $MODEL"
  fi
fi
