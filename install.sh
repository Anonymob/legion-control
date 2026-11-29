#!/usr/bin/env bash
set -eu
[[ $EUID != 0 ]] || { echo 'Run without sudo'; exit 1; }
cd -- "$(dirname -- "$0")"
base=$HOME/.local/share/legion-control
mkdir -p "$base/bin" "$base/config" "$HOME/.local/bin" "$HOME/.local/share/applications"
install -m755 bin/* "$base/bin/"
install -m644 config/profiles.tsv "$base/config/"
for name in legion-profile legion-control; do
  path=$HOME/.local/bin/$name
  if [[ -e $path && ! -L $path ]]; then cp -n "$path" "$path.pre-legion"; fi
  rm -f "$path"
  printf '#!/usr/bin/env bash\nexec %q "$@"\n' "$base/bin/$name" > "$path"
  chmod 755 "$path"
done
cat > "$HOME/.local/share/applications/legion-control.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Legion Control
Exec="$base/bin/legion-control"
Icon=preferences-system-performance
Terminal=false
Categories=System;Utility;
DESKTOP
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 || true
printf 'Installed. Run %s doctor\n' "$HOME/.local/bin/legion-profile"
