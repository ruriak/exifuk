#!/usr/bin/env bash
# Installs the EXIFUK icon and desktop entry for the current user, pointing at
# this checkout's ./exifuk binary. Safe to re-run.
set -euo pipefail

repo="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
data="${XDG_DATA_HOME:-$HOME/.local/share}"

install -Dm644 "$repo/assets/icon-256.png" "$data/icons/hicolor/256x256/apps/exifuk.png"
install -Dm644 "$repo/assets/icon-512.png" "$data/icons/hicolor/512x512/apps/exifuk.png"
sed -e "s|^Exec=.*|Exec=\"$repo/exifuk\" %f|" -e "s|^TryExec=.*|TryExec=$repo/exifuk|" "$repo/assets/exifuk.desktop" > "$data/applications/exifuk.desktop"
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$data/applications" >/dev/null 2>&1 || true
fi
echo "Installed EXIFUK desktop entry and icon under $data"
