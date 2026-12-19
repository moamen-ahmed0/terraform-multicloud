# 0001 — Default vault type

- **Status:** Accepted
- **Date:** 2026-05-23

## Context

A KMS vault is the container that holds keys. OCI offers two vault types:

1. **DEFAULT** — keys live on a shared HSM partition managed by OCI. No fixed monthly cost; you pay per key version and per API call. Keys can still be HSM-backed (FIPS 140-2 Level 3).
2. **VIRTUAL_PRIVATE** — keys live on a dedicated HSM partition reserved for the tenancy. Flat monthly fee per vault (significant), independent of usage. Required for workloads with hard tenancy-isolation requirements.

We don't have a regulatory or contractual requirement that forces a dedicated HSM partition. The shared partition in a DEFAULT vault is still FIPS 140-2 Level 3 certified, and key material is never exposed outside the HSM regardless of vault type. The protection boundary that matters for our threat model — key material never leaves the HSM — is the same in both.

## Decision

Use a DEFAULT vault for all workload keys.

```hcl
vault_type = "DEFAULT"
```

Wired at [oci/vault/main.tf:21](../main.tf#L21).

See [[0002-key-protection-mode-hsm]] for the related decision on per-key protection mode.

## Alternatives

- **VIRTUAL_PRIVATE** — gives a dedicated HSM partition. Rejected: large fixed monthly cost per vault with no security benefit for our workloads, since we don't have a tenancy-isolation requirement and DEFAULT vaults already back HSM keys with the same FIPS 140-2 Level 3 hardware.
