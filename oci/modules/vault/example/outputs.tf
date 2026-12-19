# ------------------------------------------------------------------
# Vault example: outputs
# ------------------------------------------------------------------

output "vault_id" {
  value       = module.vault.vault_id
  description = "Created vault OCID"
}

output "key_ids" {
  value       = module.vault.key_ids
  description = "Map of workload key → ID (same keys as workload_keys in root module)"
}
