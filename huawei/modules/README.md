# Huawei Cloud modules

| Module | What it creates |
| --- | --- |
| [network](network/) | VPC, subnets from YAML, NAT gateway, VPC endpoints (SWR, OBS), flow logs, site-to-site VPN |
| [iam](iam/) | Groups, users, policies and agencies from YAML; credentials stored in CSMS |
| [dns](dns/) | Public and private DNS zones and records from YAML, inbound endpoint |
| [obs](obs/) | OBS buckets from YAML |
| [database](database/) | RDS (MySQL, PostgreSQL) from YAML; credentials stored in CSMS |
| [cce](cce/) | CCE cluster (ENI networking), node pools from YAML, add-ons, pod identities |
| [cloudflareTunnel](cloudflareTunnel/) | VM running a Cloudflare Tunnel for private access |

Each module has an `example/` and a `readme.md` with every input and output.

## Common inputs

| Input | Default | Meaning |
| --- | --- | --- |
| `environment` | (required) | Environment name, used in resource names |
| `name_prefix` | `null` | Optional prefix for resource names |

## Format

`terraform fmt -recursive`
