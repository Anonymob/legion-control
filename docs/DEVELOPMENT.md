# Development journal
## 2026-11-29 — initial prototype
Reference: Legion Pro 5 16IRX9, 83DF, N0CN35WW, Arch Linux, KDE Plasma. User reports successful recovery of Hybrid graphics after investigation of Lenovo GameZone WMI/ACPI policy and dGPU notification. Prior screenshots showed RTX 4060 absent in Dynamic mode and available in Discrete mode; getter returned 0x1. The recovery sequence was reported successful, but persistence and independent reproduction have not been established. No raw firmware calls are included in this application.
Observed display eDP-1, 2560x1600, mode 1 at 240 Hz and mode 2 at 60 Hz. IDs can change, so resolve by advertised resolution/rate. User reports power-saver/balanced synchronization; performance/custom synchronization unresolved. Activities created per user report.
Decision: Bash backend, TSV configuration, KDialog frontend, local logs, dry run, readback and best-effort rollback. No sudo at runtime. No automatic startup. Do not publish firmware dumps, device UUIDs, usernames or raw logs without review.
Validation: syntax and profile-list smoke tests in build environment; real KDE/hardware test remains pending. Report distro, Plasma version, command, expected/actual behavior, sanitized log and reproducibility for issues.
Next: real-device acceptance tests, then configurable app launchers and profile policies, then Qt interface. Never change power policy during an important running workload without consent.



## Sprint 01 — Initial hardware validation

**Date:** 29 November 2026

**Reference hardware:**
- Lenovo Legion Pro 5 16IRX9 (83DF)
- Intel Core i7-14650HX
- NVIDIA RTX 4060
- Intel integrated graphics
- BIOS N0CN35WW
- Arch Linux
- KDE Plasma 6 / Wayland
- 2560 × 1600, 240 Hz display

**Result:** Initial profile-switching workflow successfully tested by the developer on the reference laptop.

**Implemented capabilities:**
- Dynamic KDE Activity discovery
- Profile-based desktop switching
- Power policy automation
- Display refresh rate automation
- KDialog-based graphical interface
- Runtime event logging
- Configuration-driven architecture

**Pending validation:**
- All eight profile combinations
- Performance mode synchronization
- Rollback and failure recovery
- Multiple display configurations
- Compatibility with other Legion models

**Engineering decision:** Continue using supported Linux interfaces rather than automatically invoking undocumented firmware methods.

**Status:** Functional alpha prototype.



