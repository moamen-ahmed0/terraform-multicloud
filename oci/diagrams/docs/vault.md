# Vault

![vault](../exports/vault-module.svg)

One shared vault per environment, holding all keys and secrets.

| Resource | Detail |
|---|---|
| Vault | `<env>-kms-vault`, DEFAULT type |
| Workload keys | one HSM-backed AES-256 key per entry in `workload_keys`, named `<env>-<name>` |
| `time_sleep.wait_for_vault` | 180s wait after the vault is created, until its endpoint resolves |

Keys are created inside the vault via its `management_endpoint`. They wait on
`time_sleep.wait_for_vault`, because a fresh vault's endpoint is not resolvable
straight away and key creation fails until it is.

**Which output to use** — a module that *creates a key* needs
`vault_management_endpoint`; a module that *stores a secret* needs `vault_id`.

**Outputs** — `vault_id` · `vault_management_endpoint` · `key_ids` (name → OCID)
