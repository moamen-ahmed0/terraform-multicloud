# ------------------------------------------------------------------
# S3 example: outputs
# ------------------------------------------------------------------

output "bucket_arns" {
  description = "Created bucket ARNs"
  value       = module.s3.bucket_arns
}

output "kms_key_arn" {
  description = "KMS key used by the buckets"
  value       = module.s3.kms_key_arn
}
