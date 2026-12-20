# ------------------------------------------------------------------
# OBS module: outputs
# ------------------------------------------------------------------
output "bucket_ids" {
  description = "Map of logical bucket name -> bucket ID"
  value       = { for k, b in huaweicloud_obs_bucket.this : k => b.id }
}

output "bucket_names" {
  description = "Map of logical bucket name -> actual bucket name"
  value       = { for k, b in huaweicloud_obs_bucket.this : k => b.bucket }
}

output "bucket_domain_names" {
  description = "Map of logical bucket name -> bucket domain name"
  value       = { for k, b in huaweicloud_obs_bucket.this : k => b.bucket_domain_name }
}

output "bucket_regions" {
  description = "Map of logical bucket name -> region"
  value       = { for k, b in huaweicloud_obs_bucket.this : k => b.region }
}
output "bucket_endpoint" {
  description = "Map of logical bucket name -> bucket domain name (OBS endpoint)"
  value       = { for k, b in huaweicloud_obs_bucket.this : k => b.bucket_domain_name }
}
