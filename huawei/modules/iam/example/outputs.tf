# ------------------------------------------------------------------
# IAM example: outputs
# ------------------------------------------------------------------
output "group_ids" {
  description = "Created IAM group IDs"
  value       = module.iam.group_ids
}

output "user_ids" {
  description = "Created IAM user IDs"
  value       = module.iam.user_ids
  sensitive   = true
}

output "policy_ids" {
  description = "Created custom policy IDs"
  value       = module.iam.policy_ids
}

output "agency_ids" {
  description = "Created agency IDs"
  value       = module.iam.agency_ids
}

output "credential_secret_names" {
  description = "Generated credential secret names"
  value       = module.iam.credential_secret_names
}
