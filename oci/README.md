# Oracle Cloud (OCI)

```
oci/
├── modules/          reusable modules, each with an example/ and a readme.md
├── envs/
│   ├── global/       tenancy-wide: the governance tag namespace (apply once, first)
│   ├── staging/      uses ../../modules/*
│   └── production/   uses ../../modules/*
└── diagrams/         module diagrams (draw.io)
```

## Environments

Staging and production run the same code. Only `terraform.tfvars` and `config/*.yaml` differ:

| | Staging | Production |
| --- | --- | --- |
| VCN | `10.10.0.0/16` | `10.20.0.0/16` |
| OKE workload pool | 1–3 nodes, 2 OCPU / 16 GB | 3–6 nodes, 4 OCPU / 32 GB |
| MySQL | `MySQL.2`, single node, 7-day backups | `MySQL.4`, highly available, 30-day backups, point-in-time recovery, delete protection |
| DNS zone | `staging.example.com` | `example.com` |

Each environment uses: vault, network, iam, dns, objectStorage, database, oke, cloudflareTunnel and observability.

## Deploy

1. Replace the `<...>` placeholders in `terraform.tfvars`.
2. Apply `global` once, first:
   ```bash
   cd oci/envs/global
   terraform init && terraform apply
   ```
3. Then each environment:
   ```bash
   cd oci/envs/staging
   terraform init && terraform plan && terraform apply
   ```

## Naming

- **Resource names:** `<name_prefix>-<environment>-<component>`, for example `staging-cloudflare-tunnel`. With `name_prefix = "acme"` it becomes `acme-staging-cloudflare-tunnel`. No prefix by default. Use the same prefix everywhere.
- **OKE subnets by role:** the `subnet_names` input maps each role to a subnet. Defaults: `cp-subnet`, `workload-subnet`, `pods-subnet`, `public-lb-subnet`, `internal-lb-subnet`.
- **Names written in config files** (IAM groups, users, dynamic groups, buckets) are used as written, so they include the environment.

## Tags

`envs/global` creates the governance tag namespace (default `governance`). With `use_defined_tags = true` (the default in the environments), every module applies `Environment`, `Team`, `ManagedBy`, `Module` and more as defined tags, which show up in cost reports. See [the tagging ADR](modules/tagging/adr/0001-defined-tags-governance-namespace.md).

## Versions

| | Version |
| --- | --- |
| Terraform | 1.17.3 |
| oracle/oci | 10.0.0 |
| hashicorp/tls | 4.4.2 |
| hashicorp/random | 3.9.1 |
| hashicorp/time | 0.14.2 |
| oracle-terraform-modules/oke/oci | 5.5.4 |

Modules set minimum versions (`>=`). Environments pin exact versions.
