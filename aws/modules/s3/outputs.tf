# ------------------------------------------------------------------
# S3 module: outputs
# ------------------------------------------------------------------

output "bucket_ids" {
  description = "Map of bucket name -> bucket ID."
  value       = { for k, b in aws_s3_bucket.this : k => b.id }
}

output "bucket_arns" {
  description = "Map of bucket name -> bucket ARN."
  value       = { for k, b in aws_s3_bucket.this : k => b.arn }
}

output "bucket_regional_domain_names" {
  description = "Map of bucket name -> regional domain name."
  value       = { for k, b in aws_s3_bucket.this : k => b.bucket_regional_domain_name }
}

output "kms_key_arn" {
  description = "ARN of the KMS key that encrypts the buckets."
  value       = aws_kms_key.this.arn
}
