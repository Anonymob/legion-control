# Cozy Legion AI Control Center

## Purpose

A modular workstation management application for
Arch Linux and KDE Plasma.

## Architecture

- legion-control: KDialog graphical interface
- legion-profile: Workspace profile management
- legion-telemetry: Hardware monitoring
- legion-services: On-demand service management
- legion-ai: Python environment management
- legion-resources: Workload inspection
- legion-doctor: Centralized diagnostics

## AI Workspace

The existing AI laboratory is located at:

~/Workspace/AI/

The Control Center manages existing infrastructure.
It does not create or install AI frameworks.

## Installation

Run without sudo:

    ./install.sh --dry-run
    ./install.sh

## Usage

    legion-control
    legion-telemetry
    legion-services status
    legion-ai status
    legion-resources status
    legion-doctor full

## Safety Principles

- Explicit authorization for service operations.
- No automatic workload termination.
- No automatic model unloading.
- No automatic driver or kernel modifications.
- Isolated Python environments.
- Deployment backups before installation.
- Advisory resource policies.
- Manual rollback.

## Recovery

    ./rollback.sh BACKUP_DIRECTORY

Use the backup directory printed by the installer.

## Known Limitations

- Hardware telemetry is collected on demand.
- The graphical interface uses KDialog.
- Resource policies are advisory, not enforced.
- Docker workload detection is not atomic.
- AI framework functionality requires separate testing.
- Deployment rollback is not an atomic transaction.

