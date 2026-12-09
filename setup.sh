#!/usr/bin/env bash
set -euo pipefail
T="$(cd "$(dirname "$0")" && pwd)"; cd "$T"
CHROME_VERSION=158.0.8127.107

command -v node >/dev/null || { echo "Node.js 18+ is required"; exit 1; }
[ -d /mnt/c/Windows/Fonts ] || { echo "Run this in WSL (needs /mnt/c/Windows/Fonts)"; exit 1; }
ls /mnt/c/Windows/Fonts | grep -qi '^NotoSansJP' || echo "WARNING: Noto Sans JP is not installed in Windows. Kana will use a different font."

npm ci
npx -y @puppeteer/browsers install "chrome-headless-shell@$CHROME_VERSION" --path "$T/browsers"

# Chrome needs libnss3/libnspr4. Use the system copy if present, otherwise unpack locally (no sudo).
if ! ldconfig -p | grep -q libnss3.so; then
  tmp="$(mktemp -d)"; (cd "$tmp" && apt-get download libnspr4 libnss3)
  mkdir -p "$T/libs"; for d in "$tmp"/*.deb; do dpkg -x "$d" "$T/libs"; done; rm -rf "$tmp"
fi

mkdir -p ~/.local/bin && ln -sf "$T/mpe-pdf" ~/.local/bin/mpe-pdf

echo "Done. Usage: mpe-pdf <file.md|dir> [...]"
