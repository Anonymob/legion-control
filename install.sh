#!/usr/bin/env bash

set -euo pipefail
umask 077

[[ $EUID != 0 ]] || {
    echo "Run without sudo."
    exit 1
}

ROOT=$(cd -- "$(dirname -- "$0")" && pwd)

BASE="$HOME/.local/share/legion-control"
BIN="$HOME/.local/bin"
APPS="$HOME/.local/share/applications"
ICONS="$HOME/.local/share/icons/hicolor/scalable/apps"

STATE="${XDG_STATE_HOME:-$HOME/.local/state}/legion-control"
BACKUPS="$STATE/backups"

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

case "${1:-}" in
    ""|--dry-run) ;;
    *)
        echo "Usage: ./install.sh [--dry-run]"
        exit 1
        ;;
esac

echo "===== PRE-INSTALLATION VALIDATION ====="

for cmd in "${COMMANDS[@]}"; do
    [[ -x "$ROOT/bin/$cmd" ]] || {
        echo "Missing backend: $cmd"
        exit 1
    }

    bash -n "$ROOT/bin/$cmd"
done

for config in profiles.tsv resources.tsv; do
    [[ -r "$ROOT/config/$config" ]] || {
        echo "Missing configuration: $config"
        exit 1
    }
done

[[ -r "$ROOT/assets/legion-control.svg" ]]

bash "$ROOT/tests/smoke.sh"

echo "Application: $BASE"
echo "Commands:    $BIN"
echo "Launchers:   $APPS"
echo "Icons:       $ICONS"
echo "Backups:     $BACKUPS"

if [[ ${1:-} == --dry-run ]]; then
    echo "Dry run complete. No files changed."
    exit 0
fi

mkdir -p "$BACKUPS"

exec 9>"$STATE/install.lock"
flock -n 9 || {
    echo "Another installation is running."
    exit 1
}

backup=$(mktemp -d "$BACKUPS/pre-install-XXXXXX")

mkdir -p \
    "$backup/bin" \
    "$backup/applications" \
    "$backup/icons"

echo "Creating deployment backup: $backup"

if [[ -e "$BASE" ]]; then
    cp -a "$BASE" "$backup/application"
fi

for cmd in "${COMMANDS[@]}"; do
    if [[ -e "$BIN/$cmd" || -L "$BIN/$cmd" ]]; then
        cp -a "$BIN/$cmd" "$backup/bin/"
    fi
done

for launcher in "${LAUNCHERS[@]}"; do
    path="$APPS/$launcher.desktop"

    if [[ -e "$path" || -L "$path" ]]; then
        cp -a "$path" "$backup/applications/"
    fi
done

if [[ -e "$ICONS/legion-control.svg" ||
      -L "$ICONS/legion-control.svg" ]]; then
    cp -a "$ICONS/legion-control.svg" "$backup/icons/"
fi

mkdir -p "$BASE/bin" "$BASE/config" "$BIN" "$APPS" "$ICONS"

echo "===== INSTALLING BACKENDS ====="

for cmd in "${COMMANDS[@]}"; do
    install -m755 "$ROOT/bin/$cmd" "$BASE/bin/$cmd"

    # Remove old wrappers only after backing them up.
    rm -f -- "$BIN/$cmd"

    printf '#!/usr/bin/env bash\nexec %q "$@"\n' \
        "$BASE/bin/$cmd" > "$BIN/$cmd"

    chmod 755 "$BIN/$cmd"

    echo "Installed: $cmd"
done

install -m644 \
    "$ROOT/config/profiles.tsv" \
    "$ROOT/config/resources.tsv" \
    "$BASE/config/"

install -m644 \
    "$ROOT/assets/legion-control.svg" \
    "$ICONS/legion-control.svg"

desktop_entry() {
    local id="$1"
    local name="$2"
    local comment="$3"
    local option="$4"

    cat > "$APPS/$id.desktop" <<DESKTOP
[Desktop Entry]
Version=1.0
Type=Application
Name=$name
Comment=$comment
Exec="$BASE/bin/legion-control" $option
Icon=legion-control
Terminal=false
Categories=System;Utility;
Keywords=Legion;Cozy;AI;GPU;Workstation;
DESKTOP

    chmod 644 "$APPS/$id.desktop"
}

echo "===== INSTALLING KDE LAUNCHERS ====="

desktop_entry \
    legion-control \
    "Legion Control" \
    "Cozy Legion workstation management" ""

desktop_entry \
    legion-hardware \
    "Legion Hardware Monitor" \
    "CPU, GPU, memory and battery telemetry" "--telemetry"

desktop_entry \
    legion-ai-lab \
    "Legion AI Laboratory" \
    "Manage AI development environments" "--ai"

desktop_entry \
    legion-diagnostics \
    "Legion Doctor" \
    "Workstation health diagnostics" "--diagnostics"

desktop_entry \
    legion-resource-manager \
    "Legion Resource Manager" \
    "Inspect active system workloads" "--resources"

desktop_entry \
    legion-service-manager \
    "Legion Service Manager" \
    "Manage on-demand AI services" "--services"

if command -v kbuildsycoca6 >/dev/null; then
    kbuildsycoca6 || true
fi

printf '\nInstallation completed.\n'
printf 'Backup location: %s\n' "$backup"
printf 'Run: %s/legion-control\n' "$BIN"

