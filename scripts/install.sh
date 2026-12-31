#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${REPO_ROOT}/GrimoireUI/"
DEFAULT_DEST="${HOME}/.local/share/Steam/steamapps/compatdata/3174032565/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/GrimoireUI"
DEST="${1:-${WOW_ADDONS_DIR:+${WOW_ADDONS_DIR%/}/GrimoireUI}}"
DEST="${DEST:-${DEFAULT_DEST}}"
DEST="${DEST%/}"

if [[ "$(basename "${DEST}")" != "GrimoireUI" ]]; then
    echo "ERROR: Refusing to install to '${DEST}' (target path must end in /GrimoireUI, not AddOns/)." >&2
    exit 1
fi

PARENT="$(dirname "${DEST}")"
if [[ ! -d "${PARENT}" ]]; then
    echo "ERROR: Parent AddOns directory does not exist: '${PARENT}'" >&2
    echo "Pass DEST='/path/to/Interface/AddOns/GrimoireUI' or WOW_ADDONS_DIR='/path/to/Interface/AddOns'." >&2
    exit 1
fi

mkdir -p "${DEST}"
if command -v rsync >/dev/null 2>&1; then
    rsync -a --delete "${SRC}" "${DEST}/"
else
    rm -rf "${DEST:?}/"*
    cp -a "${SRC}." "${DEST}/"
fi

echo "Installed GrimoireUI -> ${DEST}"
