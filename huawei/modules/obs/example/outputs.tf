# ------------------------------------------------------------------
# OBS example: outputs
# ------------------------------------------------------------------
output "bucket_ids" {
  description = "Created bucket IDs"
  value       = module.obs.bucket_ids
}

output "bucket_names" {
  description = "Created bucket names"
  value       = module.obs.bucket_names
}

output "bucket_domain_names" {
  description = "Created bucket domain names"
  value       = module.obs.bucket_domain_names
}
