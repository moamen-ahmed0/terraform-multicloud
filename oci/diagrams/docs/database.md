# Database (MySQL + PostgreSQL)

![database](../exports/database-module.svg)

One DB system per entry in the databases file (`database_config_file`), under
`mysql:` or `postgresql:`. Each entry gets its own:

| Resource | Purpose |
|---|---|
| KMS key (`oci_kms_key.mysql` / `.postgresql`) | encrypts the DB, its backups, and the stored credentials |
| `random_password` + `random_id` | generated admin credential |
| `oci_vault_secret.db_credentials` | `{username, password, host, ip, port}` in the Vault |
| NSG + rules | ingress from the VCN (+ `allowed_cidrs`), egress all — see below |
| custom configuration (optional) | from `configurations:`, like an RDS parameter group (on MySQL, applying it restarts the DB) |
| MySQL only: `oci_identity_policy.mysql` + `time_sleep.iam_propagation` | lets the MySQL service use the key; waits for the policy before the DB system |
| MySQL only: `oci_mysql_replica.read` (optional) | read replica from `read_replicas:`; needs MySQL.8 or larger |

The DB system sits in a private subnet. Names are
`lower(replace("<env>-<scope>-mysql", "_", "-"))` (or `-postgresql`).

## Networking

| | |
|---|---|
| Route table | private — `0.0.0.0/0` via NAT, OCI services via SGW |
| Security list | private — ingress: TCP from VCN only + ICMP 3/4 · egress: allow all |
| NSG (MySQL) | ingress TCP 3306 + 33060 from the VCN · 3306 from each `allowed_cidrs` entry · egress allow all |
| NSG (PostgreSQL) | ingress TCP 5432 from the VCN and each `allowed_cidrs` entry · egress allow all |

**`allowed_cidrs`** — extra sources outside the VCN, e.g. a peered network.
Defaults to `[]`.

**Restore** — `restore:` provisions from a backup (`BACKUP`) or a source DB
system at a point in time (`PITR`). It applies at creation only.

> ICMP Type 3 Code 4 (PMTUD) lets routers signal "packet too big".
