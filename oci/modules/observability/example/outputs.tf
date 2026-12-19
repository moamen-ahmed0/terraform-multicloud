# ------------------------------------------------------------------
# Observability example: outputs
# ------------------------------------------------------------------

output "bucket_names" {
  value = module.observability.bucket_names
}

output "s3_endpoint" {
  value = module.observability.s3_endpoint
}

output "vault_secret_id" {
  value = module.observability.vault_secret_id
}

output "observability_user_name" {
  value = module.observability.observability_user_name
}
