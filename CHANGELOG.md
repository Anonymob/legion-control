# Changelog
## 0.1.0-alpha — 2026-11-29
- Eight configurable profiles, activity discovery, power and refresh requests.
- KDialog selector, desktop entry, dry-run, local logs and best-effort rollback.
- Initial documentation and syntax smoke tests.
- Known limitations: reference display configuration, no actual hardware validation yet, no firmware or GPU switching, no automatic activity listener.
## [Unreleased]

### Fixed
- LC-001: Isolated powerprofilesctl from active
  Python virtual environments.
- LC-002: Resolved configuration discovery failure
  caused by incorrect backend deployment.

### Validated
- Profile switching with an active Python 3.12 venv.
- Profile switching after reinstalling through install.sh.
- Compatibility with the reference Legion workstation.
