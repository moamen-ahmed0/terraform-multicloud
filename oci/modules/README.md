# OCI modules

| Module | What it creates |
| --- | --- |
| [tagging](tagging/) | Governance tag namespace and keys (once per tenancy) |
| [network](network/) | VCN, subnets from YAML, gateways, route tables, flow logs, peering, site-to-site VPN |
| [vault](vault/) | KMS vault and encryption keys |
| [iam](iam/) | Groups, users, dynamic groups and policies from YAML; credentials stored in the vault |
| [dns](dns/) | Public and private DNS zones and records from YAML |
| [objectStorage](objectStorage/) | Encrypted buckets from YAML |
| [database](database/) | MySQL and PostgreSQL DB systems from YAML; credentials stored in the vault |
| [oke](oke/) | OKE cluster (VCN-native pods), node pools from YAML, optional night-time scale-down |
| [cloudflareTunnel](cloudflareTunnel/) | VM running a Cloudflare Tunnel for private access |
| [observability](observability/) | Buckets, IAM user and secrets for the monitoring stack |

Each module has an `example/` and a `readme.md` with every input and output. Design decisions are in `adr/` (oke, tagging, vault). Diagrams: [../diagrams](../diagrams/).

## Common inputs

| Input | Default | Meaning |
| --- | --- | --- |
| `environment` | (required) | Environment name, used in resource names |
| `name_prefix` | `null` | Optional prefix for resource names |
| `use_defined_tags` | `false` | Apply governance tags as OCI defined tags |
| `tag_namespace` | `"governance"` | The tag namespace from the tagging module |

## Format

`terraform fmt -recursive`
