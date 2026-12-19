# OKE Module — Architecture Decision Records

Decisions baked into the OKE module under [oci/oke/](..). Each ADR records what was chosen and what was considered. ADRs are immutable — to change a decision, add a new ADR that supersedes the old one.

## Status

- **Accepted** — currently in effect.
- **Deprecated** — no longer in effect.

## Index

| #    | Title                                                                | Status   |
| ---- | -------------------------------------------------------------------- | -------- |
| 0001 | [Use enhanced clusters](0001-cluster-type-enhanced.md)               | Accepted |
| 0002 | [VCN-native pod networking (OciVcnIpNative)](0002-cni-vcn-native.md) | Accepted |
| 0003 | [Managed OKE add-ons over self-installed](0003-managed-addons.md)    | Accepted |
| 0004 | [Managed node pools over virtual nodes](0004-managed-node-pools.md)  | Accepted |
| 0005 | [Paravirtualized block volume attachments](0005-block-volume-paravirtualized.md) | Accepted |

## Template

Use [TEMPLATE.md](TEMPLATE.md) as the starting point for new ADRs. Number sequentially, never reuse numbers.
