# ------------------------------------------------------------------
# S3 module: local values
# ------------------------------------------------------------------

locals {
  buckets = toset(yamldecode(file(var.buckets_file)).buckets)

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "s3"
    Team        = "platform-infrastructure"
  }
}
