# ------------------------------------------------------------------
# IAM example: outputs
# ------------------------------------------------------------------

output "group_arns" {
  value = module.iam.group_arns
}

output "user_arns" {
  value = module.iam.user_arns
}

output "role_arns" {
  value = module.iam.role_arns
}

output "policy_arns" {
  value = module.iam.policy_arns
}

output "credential_secret_names" {
  description = "Map of user -> { credential type -> Secrets Manager secret name } for generated credentials."
  value       = module.iam.credential_secret_names
}
