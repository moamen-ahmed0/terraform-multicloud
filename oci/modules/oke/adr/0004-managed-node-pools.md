# 0004 — Managed node pools over virtual nodes

- **Status:** Accepted
- **Date:** 2026-05-17

## Context

OKE offers two worker types:

1. **Managed node pools** — OCI provisions real VMs that join the cluster. We pick the shape and size.
2. **Virtual nodes** — serverless. No VMs; pay per pod. Pod placement and OS are abstracted away.

Virtual nodes have limited DaemonSet support and a different pod-networking model that doesn't pair cleanly with `OciVcnIpNative` ([ADR 0002](0002-cni-vcn-native.md)) and the OCI managed add-ons we use ([ADR 0003](0003-managed-addons.md)).

## Decision

Use managed node pools for all workers.

```hcl
worker_pool_mode = "node-pool"
```

Wired at [oci/oke/main.tf:301](../main.tf#L301).

## Alternatives

- **Virtual nodes** — no VM management, pay-per-pod. Rejected; doesn't support our DaemonSets and add-on set.
- **Self-managed nodes** — bring our own VMs. Rejected; image baking + patching ops burden not worth the control.

