# 0001 — Use enhanced OKE clusters

- **Status:** Accepted
- **Date:** 2026-05-17

## Context

OCI offers **Basic** and **Enhanced** OKE clusters. Features we depend on are Enhanced-only:

- Workload Identity (pods authenticate to OCI via Kubernetes service account, gated by IAM policies)
- Managed cluster add-ons (CertManager, NativeIngressController, ClusterAutoscaler — see [ADR 0003](0003-managed-addons.md))
- Higher pod density per node

Basic is free for the control plane but lacks the above.

## Decision

Use `cluster_type = "enhanced"` in every environment, including POC.

Wired at [oci/oke/main.tf:186](../main.tf#L186).

## Alternatives considered

- **Basic cluster** — cheaper, but blocks workload identity and managed add-ons. Migration Basic → Enhanced is destructive.
- **Mixed (Basic dev, Enhanced prod)** — rejected; we want dev to expose the same auth and add-on UX as prod.

## References

- OCI docs: [Basic vs Enhanced clusters](https://docs.oracle.com/en-us/iaas/Content/ContEng/Concepts/contengcomparingenhancedwithbasicclusters_topic.htm)
- [oci/oke/main.tf:186](../main.tf#L186)
