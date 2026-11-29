# Legion Control (v0.1.0-alpha)
An unofficial, user-space KDE Plasma profile automation project. Not affiliated with Lenovo or KDE.

## Install on Arch
From a normal Plasma terminal (not root):
```
sudo pacman -S --needed kdialog libnotify power-profiles-daemon python-gobject kscreen qt6-tools
bash install.sh
~/.local/bin/legion-profile doctor
~/.local/bin/legion-profile --dry-run focus
~/.local/bin/legion-profile focus
~/.local/bin/legion-profile personal
~/.local/bin/legion-control
```
Create the eight activities named in config/profiles.tsv first. The reference laptop has eDP-1 and 2560x1600 at 60/240 Hz. Set LEGION_OUTPUT if needed. Copy config/profiles.tsv to ~/.config/legion-control/profiles.tsv to edit policies. No configuration is sourced as shell code.

Runtime logs: ~/.local/state/legion-control/events.log (or XDG_STATE_HOME). Logs are local, not uploaded. Review before sharing. Dry-run performs queries but no requested setting changes. Failed switches attempt rollback; rollback is best effort, not atomic. Power profile performance may be unavailable; the switch then fails rather than silently claiming success. No GPU switching, firmware writes, service changes or app launches. Activity changes outside the menu do not apply policies.

## Development
Run `bash tests/smoke.sh`. See docs/DEVELOPMENT.md and CHANGELOG.md. GPL-3.0-only proposed for this starter; confirm licensing before public release.
