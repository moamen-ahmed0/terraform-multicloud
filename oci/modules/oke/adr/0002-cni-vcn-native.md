# 0002 — Use OciVcnIpNative pod networking

- **Status:** Accepted
- **Date:** 2026-05-17

## Context

OKE supports two CNIs:

1. **Flannel overlay** — pods get IPs from an overlay range, no VCN visibility.
2. **OCI VCN-Native Pod Networking (`npn` / `OciVcnIpNative`)** — pods get real VCN IPs from a dedicated pods subnet.

We need:

- **NSGs and security lists applied per pod**, so we can isolate at the network layer.
- **Direct routing from pods to OCI services** (Object Storage, OCI Vault, internal DB endpoints) without going through nodes' NAT — OCI logs and IAM policies see the pod's IP, not the node's. Required for workload identity attribution and per-pod DB-side ACLs.

## Decision

Use `cni_type = "npn"` (OCI VCN-Native Pod Networking) with a dedicated `pods-subnet`.

Wired at [oci/oke/main.tf:187](../main.tf#L187) and [oci/oke/main.tf:201](../main.tf#L201).

`pods-subnet` is provisioned as **/17** in the network module ([oci/network/locals.tf](../../network/locals.tf)) — 32,768 IPs.

## Alternatives

- **Flannel overlay** — easier IP planning, but loses per-pod NSGs and SNATs pod traffic to the node, losing source identity.
- **VCN-native with a small pods subnet (/22 or /24)** — each node consumes ~31 IPs (one per `max_pods_per_node`); a /22 caps at ~33 nodes. /17 gives runway.
