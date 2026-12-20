# AWS modules

| Module | What it creates |
| --- | --- |
| [network](network/) | VPC, subnets from YAML, NAT gateway, route tables, flow logs, VPN subnets, S3 gateway endpoint |
| [iam](iam/) | Groups, users, roles and policies from YAML; credentials stored in Secrets Manager |
| [s3](s3/) | S3 buckets from YAML: KMS encryption, versioning, public access blocked, TLS only |
| [database](database/) | RDS (MySQL, PostgreSQL, SQL Server Express) from YAML; credentials stored in Secrets Manager |
| [eks](eks/) | EKS cluster, self-managed node groups from YAML, add-ons, KMS keys, cluster-autoscaler role |
| [sns-sqs](sns-sqs/) | SNS topic with SQS queues and dead-letter queues, KMS encrypted |
| [cloudflareTunnel](cloudflareTunnel/) | EC2 VM running a Cloudflare Tunnel for private access; shell through SSM, no SSH |

Each module has a `readme.md` with every input and output. network, iam, s3, database and cloudflareTunnel also have an `example/`.

## Common inputs

| Input | Default | Meaning |
| --- | --- | --- |
| `environment` | (required) | Environment name, used in resource names |
| `name_prefix` | `null` | Optional prefix for resource names |

## Format

`terraform fmt -recursive`
