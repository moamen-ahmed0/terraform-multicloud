# 0005 — Paravirtualized block volume attachments

- **Status:** Accepted
- **Date:** 2026-05-17

## Context

When a worker node needs an extra disk (for example, a Kubernetes PersistentVolumeClaim), OCI has to attach that disk to the VM. There are two ways to do it:

1. **Paravirtualized (PV)** — OCI attaches the disk through the hypervisor. The node sees it as a normal disk right away. Nothing extra to install on the node.
2. **iSCSI** — the disk is attached over the network. The node has to run a small tool (`iscsiadm`) to find and mount it. More moving parts, more things that can break.

We replace nodes often (shape changes, image updates, autoscaler scaling). Every time a node is replaced, its disks have to detach from the old node and attach to the new one. The simpler that attach step is, the fewer ways it can fail.

Today we don't attach any extra disks (`disable_block_volume = true`), so this setting doesn't change anything yet. But the day we add a PVC, we want the safer option already locked in.

## Decision

Use paravirtualized attachments for all worker block volumes.

```hcl
worker_block_volume_type = "paravirtualized"
```

Wired at [oci/oke/main.tf:354](../main.tf#L354).

## Alternatives

- **iSCSI** — faster for disk-heavy workloads (databases, big data). Rejected: needs extra software on every node, more failure points during node cycling, and we don't run workloads that need the speed.
