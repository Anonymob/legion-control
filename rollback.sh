#!/usr/bin/env bash

set -euo pipefail
umask 077

[[ $EUID != 0 ]] || {
    echo "Run without sudo."
    exit 1
}

STATE="${XDG_STATE_HOME:-$HOME/.local/state}/legion-control"
BACKUPS="$STATE/backups"

BASE="$HOME/.local/share/legion-control"
BIN="$HOME/.local/bin"
APPS="$HOME/.local/share/applications"
ICONS="$HOME/.local/share/icons/hicolor/scalable/apps"

COMMANDS=(
    legion-control
    legion-profile
    legion-telemetry
    legion-services
    legion-ai
    legion-resources
    legion-doctor
)

LAUNCHERS=(
    legion-control
    legion-hardware
    legion-ai-lab
    legion-diagnostics
    legion-resource-manager
    legion-service-manager
)

if [[ $# -ne 1 ]]; then
    echo "Usage: ./rollback.sh BACKUP_DIRECTORY"
    echo
    echo "Available backups:"
    find "$BACKUPS" -maxdepth 1 \
        -type d -name 'pre-install-*' 2>/dev/null || true
    exit 1
fi

backup=$(realpath -e -- "$1")
backup_root=$(realpath -e -- "$BACKUPS")

[[ "$(dirname -- "$backup")" == "$backup_root" &&
   "$(basename -- "$backup")" == pre-install-* &&
   -d "$backup/bin" &&
   -d "$backup/applications" &&
   -d "$backup/icons" ]] || {
    echo "Invalid deployment backup."
    exit 1
}

echo "Restoring from: $backup"

read -r -p "Proceed with rollback? [y/N]: " answer
[[ "$answer" == y || "$answer" == Y ]] || exit 0

exec 9>"$STATE/install.lock"

flock -n 9 || {
    echo "Another deployment operation is running."
    exit 1
}

rescue=$(mktemp -d "$BACKUPS/pre-rollback-XXXXXX")

mkdir -p "$rescue"/{bin,applications,icons}
mkdir -p "$BIN" "$APPS" "$ICONS"

echo "Preserving current deployment: $rescue"

restore_file() {
    local saved="$1"
    local target="$2"
    local recovery="$3"

    if [[ -e "$target" || -L "$target" ]]; then
        mv -- "$target" "$recovery"
    fi

    if [[ -e "$saved" || -L "$saved" ]]; then
        cp -a -- "$saved" "$target"
    fi
}

restore_file \
    "$backup/application" \
    "$BASE" \
    "$rescue/application"

for cmd in "${COMMANDS[@]}"; do
    restore_file \
        "$backup/bin/$cmd" \
        "$BIN/$cmd" \
        "$rescue/bin/$cmd"
done

for launcher in "${LAUNCHERS[@]}"; do
    restore_file \
        "$backup/applications/$launcher.desktop" \
        "$APPS/$launcher.desktop" \
        "$rescue/applications/$launcher.desktop"
done

restore_file \
    "$backup/icons/legion-control.svg" \
    "$ICONS/legion-control.svg" \
    "$rescue/icons/legion-control.svg"

command -v kbuildsycoca6 >/dev/null && \
    kbuildsycoca6 || true

echo
echo "Rollback completed."
echo "Previous deployment preserved at: $rescue"
