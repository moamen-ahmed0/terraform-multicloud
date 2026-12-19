# 0003 — Use OCI managed add-ons over Helm where supported

- **Status:** Accepted
- **Date:** 2026-05-17

## Context

Common cluster components (DNS, ingress, metrics, autoscaler, cert-manager) can be installed either as Helm releases we manage, or as OCI managed add-ons. With managed add-ons OCI owns version compatibility against the Kubernetes version; we just pin the add-on version string.

## Decision

Use OCI managed add-ons for the supported set:

- `CoreDNS` — cluster DNS, resolves Service names to ClusterIPs.
- `KubeProxy` — node-level Service routing (iptables/IPVS rules).
- `OciVcnIpNative` — CNI; each pod gets a real VCN IP from the pods subnet.
- `CertManager` — required prerequisite for `NativeIngressController` (issues NIC's webhook cert).
- `KubernetesMetricsServer` — CPU/mem metrics for `kubectl top`, HPA, VPA.
- `NativeIngressController` — provisions OCI Load Balancers from K8s `Ingress`. Uses workload identity (`authType = "workloadIdentity"`).
- `ClusterAutoscaler` — scales node pools. Separate `oci_containerengine_addon` resource because it needs cluster + pool IDs at apply time.

All add-ons set `override_existing = true` and `remove_addon_resources_on_delete = true`.

Wired at [oci/oke/main.tf:254-296](../main.tf#L254) and [oci/oke/main.tf:372-397](../main.tf#L372).

## Alternatives

- **Self-installed nginx-ingress + cert-manager + metrics-server** — we track CVEs and upgrade choreography ourselves. OCI already does this work.
- **Mixed (OCI for some, Helm for others)** — two debugging models, inconsistent.

