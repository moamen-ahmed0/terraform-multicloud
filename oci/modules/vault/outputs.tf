# ------------------------------------------------------------------
# Vault module: outputs
# ------------------------------------------------------------------

output "vault_id" {
  description = "OCID of the KMS vault created by this module. Routed through the propagation delay so consumers wait before using it."
  value       = time_sleep.wait_for_vault.triggers["vault_id"]
}

output "vault_management_endpoint" {
  description = "Management endpoint of the KMS vault created by this module. Routed through the propagation delay so consumers wait before creating keys."
  value       = time_sleep.wait_for_vault.triggers["management_endpoint"]
}

output "key_ids" {
  description = "Map of workload key name to key OCID (e.g. key_ocids[\"oke-cluster-key\"])."
  value = {
    for k, v in oci_kms_key.workload : k => v.id
  }
}
