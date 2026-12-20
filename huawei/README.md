# Huawei Cloud

```
huawei/
├── modules/          reusable modules, each with an example/ and a readme.md
└── envs/
    ├── global/       account-wide: the EVSAccessKMS agency (apply once, first)
    ├── staging/      uses ../../modules/*
    └── production/   uses ../../modules/*
```

## Environments

Staging and production run the same code. Only `terraform.tfvars` and `config/*.yaml` differ:

| | Staging | Production |
| --- | --- | --- |
| VPC | `10.30.0.0/16` | `10.40.0.0/16` |
| CCE workload pool | 1–3 nodes, `c9.large.2` | 3–6 nodes, `c9.xlarge.2` |
| RDS MySQL | `rds.mysql.n1.large.4`, single AZ, 7-day backups | `rds.mysql.n1.large.4.ha`, multi-AZ, 30-day backups |
| DNS zone | `staging.example.com` | `example.com` |

Each environment uses: network, iam, dns, obs, database, cce and cloudflareTunnel.

## Deploy

1. Set your credentials: `export HW_ACCESS_KEY=... HW_SECRET_KEY=...`
2. Replace the `<...>` placeholders in `terraform.tfvars`. OBS bucket names are unique across Huawei Cloud: change `example` in `config/buckets.yaml`.
3. Apply `global` once, first, and copy its `evs_kms_agency_id` output into each environment's `terraform.tfvars`:
   ```bash
   cd huawei/envs/global
   terraform init && terraform apply
   ```
4. Then each environment:
   ```bash
   cd huawei/envs/staging
   terraform init && terraform plan && terraform apply
   ```

## Naming

- **Resource names:** `<name_prefix>-<environment>-<component>`, for example `staging-cce`. With `name_prefix = "acme"` it becomes `acme-staging-cce`. No prefix by default.
- **Subnets by role:** CCE (`subnet_names.cp`, `subnet_names.pods`), network (`subnet_names.nat`, `subnet_names.vpc_endpoints`) and DNS (`endpoints_subnet_name`) look subnets up by role, with clean default names.
- **Region-specific defaults** (zones, image IDs, the OBS endpoint service) are inputs with af-north-1 defaults. Override them for other regions.
- **Names written in config files** (IAM groups and users, buckets) are used as written, so they include the environment.

## Versions

| | Version |
| --- | --- |
| Terraform | 1.17.3 |
| huaweicloud/huaweicloud | 1.101.0 |
| hashicorp/random | 3.9.1 |
| hashicorp/tls | 4.4.2 |

Modules set minimum versions (`>=`). Environments pin exact versions.
