#!/usr/bin/env bash
# Installs the latest Blood Frame binary (Linux x86_64) into ~/.local/bin.
set -euo pipefail

REPO="PixelCode25/blood-frame"
BIN_DIR="${BLOODFRAME_BIN_DIR:-$HOME/.local/bin}"
OS="$(uname -s)"
ARCH="$(uname -m)"

if [ "$OS" != "Linux" ] || [ "$ARCH" != "x86_64" ]; then
  echo "Only the Linux x86_64 binary is available for now. Build from source with Blood 0.0.25 or check the Releases." >&2
  exit 1
fi

command -v curl >/dev/null || { echo "curl is missing" >&2; exit 1; }
mkdir -p "$BIN_DIR"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

URL="https://github.com/$REPO/releases/latest/download/bloodframe"
curl -fsSL "$URL" -o "$TMP/bloodframe"
curl -fsSL "$URL.sha256" -o "$TMP/bloodframe.sha256"

if command -v sha256sum >/dev/null; then
  (cd "$TMP" && sed 's# .*/# #' bloodframe.sha256 | sha256sum -c - >/dev/null) || {
    echo "Checksum mismatch; nothing was installed." >&2; exit 1; }
fi

install -m 0755 "$TMP/bloodframe" "$BIN_DIR/bloodframe"
echo "Installed at $BIN_DIR/bloodframe"
case ":$PATH:" in *":$BIN_DIR:"*) ;; *) echo "Add $BIN_DIR to PATH if it is not there yet." ;; esac
"$BIN_DIR/bloodframe" --help | head -n 2
