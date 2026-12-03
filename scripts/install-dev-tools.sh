#!/usr/bin/env bash
# Installs small user-level dev tools into ~/.local/bin (no sudo): gitleaks, mkcert.
set -euo pipefail
BIN="$HOME/.local/bin"; mkdir -p "$BIN"
case "$(uname -m)" in aarch64|arm64) GL_ARCH=arm64; MK_ARCH=arm64;; x86_64) GL_ARCH=x64; MK_ARCH=amd64;; *) echo "unsupported arch" >&2; exit 1;; esac

latest() { curl -fsSL "https://api.github.com/repos/$1/releases/latest" | python3 -c 'import sys,json;print(json.load(sys.stdin)["tag_name"])'; }

if ! command -v gitleaks >/dev/null 2>&1 && [[ ! -x "$BIN/gitleaks" ]]; then
  v=$(latest gitleaks/gitleaks); n=${v#v}
  tmp=$(mktemp -d)
  curl -fsSL "https://github.com/gitleaks/gitleaks/releases/download/${v}/gitleaks_${n}_linux_${GL_ARCH}.tar.gz" | tar -xz -C "$tmp" gitleaks
  install -m 755 "$tmp/gitleaks" "$BIN/gitleaks"; rm -rf "$tmp"
  echo "installed gitleaks ${v}"
fi
if ! command -v mkcert >/dev/null 2>&1 && [[ ! -x "$BIN/mkcert" ]]; then
  v=$(latest FiloSottile/mkcert)
  curl -fsSL -o "$BIN/mkcert" "https://github.com/FiloSottile/mkcert/releases/download/${v}/mkcert-${v}-linux-${MK_ARCH}"
  chmod 755 "$BIN/mkcert"; echo "installed mkcert ${v}"
fi
"$BIN/gitleaks" version 2>/dev/null || gitleaks version
