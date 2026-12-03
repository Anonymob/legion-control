# ADR-0001: Multi-drive Workspace Architecture

**Date:** 2026-11-29

**Status:** Accepted — implementation pending validation

## Context

Legion Control must support workspace-specific data locations across multiple storage devices without imposing a rigid partitioning scheme.

## Reference implementation

- Primary SSD: LUKS2-encrypted Btrfs filesystem.
- Secondary SSD: LUKS2-encrypted Btrfs filesystem.
- Professional workloads reside on primary storage.
- Gaming and Focus workloads reside on secondary storage.
- Secondary storage uses separate Btrfs subvolumes.
- Automatic unlocking is managed by the operating system.

## Architectural decisions

- Workspace paths must be user-configurable.
- Storage provisioning remains outside Legion Control.
- The application must validate mount availability before accessing secondary storage.
- Profile switching must never format or repartition disks.
- Missing storage should generate an informative warning.
- Existing workloads must not be terminated during profile switching.

## Security considerations

Encryption keys and machine-specific storage identifiers must never be committed to the public repository.

Automatic unlocking establishes a shared trust boundary between primary and secondary storage.

## Consequences

Users can organize workflows across multiple storage devices while maintaining flexible capacity allocation and encryption.
