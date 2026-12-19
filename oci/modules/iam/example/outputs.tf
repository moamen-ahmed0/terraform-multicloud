# ------------------------------------------------------------------
# IAM example: outputs
# ------------------------------------------------------------------

output "group_ids" {
  value = module.iam.group_ids
}

output "user_ids" {
  value = module.iam.user_ids
}

output "dynamic_group_ids" {
  value = module.iam.dynamic_group_ids
}

output "policy_ids" {
  value = module.iam.policy_ids
}

output "credential_secret_names" {
  description = "Map of user -> { credential type -> Vault secret name } for generated credentials."
  value       = module.iam.credential_secret_names
}
