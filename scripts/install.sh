#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${REPO_ROOT}/GrimoireUI/"
DEFAULT_DEST="${HOME}/.local/share/Steam/steamapps/compatdata/3174032565/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/GrimoireUI"
DEST="${1:-${WOW_ADDONS_DIR:+${WOW_ADDONS_DIR}/GrimoireUI}}"
DEST="${DEST:-${DEFAULT_DEST}}"

mkdir -p "${DEST}"
if command -v rsync >/dev/null 2>&1; then
    rsync -a --delete "${SRC}" "${DEST}/"
else
    rm -rf "${DEST:?}/"*
    cp -a "${SRC}." "${DEST}/"
fi

echo "Installed GrimoireUI -> ${DEST}"
