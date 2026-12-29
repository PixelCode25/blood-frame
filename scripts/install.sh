#!/usr/bin/env bash
# Instala el último binario de Blood Frame (Linux x86_64) en ~/.local/bin.
set -euo pipefail

REPO="PixelCode25/blood-frame"
BIN_DIR="${BLOODFRAME_BIN_DIR:-$HOME/.local/bin}"
OS="$(uname -s)"
ARCH="$(uname -m)"

if [ "$OS" != "Linux" ] || [ "$ARCH" != "x86_64" ]; then
  echo "Por ahora solo hay binario Linux x86_64. Compilá desde fuente con Blood 0.0.25 o mirá las Releases." >&2
  exit 1
fi

command -v curl >/dev/null || { echo "Falta curl" >&2; exit 1; }
mkdir -p "$BIN_DIR"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

URL="https://github.com/$REPO/releases/latest/download/bloodframe"
curl -fsSL "$URL" -o "$TMP/bloodframe"
curl -fsSL "$URL.sha256" -o "$TMP/bloodframe.sha256"

if command -v sha256sum >/dev/null; then
  (cd "$TMP" && sed 's# .*/# #' bloodframe.sha256 | sha256sum -c - >/dev/null) || {
    echo "El checksum no coincide; no se instaló nada." >&2; exit 1; }
fi

install -m 0755 "$TMP/bloodframe" "$BIN_DIR/bloodframe"
echo "Instalado en $BIN_DIR/bloodframe"
case ":$PATH:" in *":$BIN_DIR:"*) ;; *) echo "Agregá $BIN_DIR al PATH si todavía no está." ;; esac
"$BIN_DIR/bloodframe" --help | head -n 2
