# AWS

```
aws/
├── modules/          reusable modules, each with a readme.md (most have an example/)
└── envs/
    ├── staging/      uses ../../modules/*
    └── production/   uses ../../modules/*
```

## Environments

Staging and production run the same code. Only `terraform.tfvars` and `config/*.yaml` differ:

| | Staging | Production |
| --- | --- | --- |
| VPC | `10.10.0.0/16` | `10.20.0.0/16` |
| EKS node group | 1–4 nodes, `t3.large` | 2–8 nodes, `m6i.large` |
| RDS PostgreSQL | `db.t4g.micro`, single AZ, 7-day backups | `db.m7g.large`, multi-AZ, 14-day backups |
| EKS API endpoint | public | private |

Each environment uses: network, iam, s3, database, eks, sns-sqs and cloudflareTunnel.

## Deploy

1. Sign in to AWS: `export AWS_PROFILE=...` (or SSO / environment variables).
2. Replace the `<...>` placeholders in `terraform.tfvars`. S3 bucket names are unique across AWS: change `example` in `config/buckets.yaml`.
3. Apply each environment:
   ```bash
   cd aws/envs/staging
   terraform init && terraform plan && terraform apply
   ```
4. Put the Cloudflare Tunnel token in the Secrets Manager secret named by the `cloudflare_token_secret_name` output. The VM picks it up within a minute.

## Naming

- **Resource names:** `<name_prefix>-<environment>-<component>`, for example `staging-eks`. With `name_prefix = "acme"` it becomes `acme-staging-eks`. No prefix by default.
- **Subnets by role:** network (`subnet_names.public`, `internal_lb`, `eks_nodes`) and EKS (`subnet_names.control_plane`, `nodes`) look subnets up by role, with clean default names.
- **Names written in config files** (IAM groups and users, buckets) are used as written.

## Versions

| | Version |
| --- | --- |
| Terraform | 1.17.3 |
| hashicorp/aws | 6.75.0 |
| hashicorp/random | 3.9.1 |
| hashicorp/tls | 4.4.2 |
| hashicorp/time | 0.14.2 |
| hashicorp/cloudinit | 2.4.1 |
| hashicorp/null | 3.3.2 |
| terraform-aws-modules/eks | 21.30.2 |
| terraform-aws-modules/kms | 4.2.2 |
| terraform-aws-modules/iam | 6.12.0 |

Modules set minimum versions (`>=`). Environments pin exact versions.
