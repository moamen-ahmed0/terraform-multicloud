# ------------------------------------------------------------------
# OBS module: resources
# ------------------------------------------------------------------

# ==================================================================
# Locals
# ==================================================================
locals {
  buckets_yaml = yamldecode(file(var.buckets_yaml))
  buckets      = toset(local.buckets_yaml.buckets)

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "obs"
    Team        = "platform-infrastructure"
  }
}

# ==================================================================
# KMS Key
# ==================================================================
resource "huaweicloud_kms_key" "object_storage" {
  for_each         = local.buckets
  region           = var.region
  key_alias        = "${each.value}-key"
  key_description  = "Object Storage encryption for bucket ${each.value} in ${var.environment}"
  key_algorithm    = "AES_256"
  pending_days     = "7"
  rotation_enabled = true

  tags = local.common_tags
}

# ==================================================================
# Object Storage Bucket
# ==================================================================
resource "huaweicloud_obs_bucket" "this" {
  for_each = local.buckets

  bucket        = each.value
  storage_class = "STANDARD"
  acl           = "private"
  versioning    = true
  encryption    = true
  sse_algorithm = "kms"
  kms_key_id    = huaweicloud_kms_key.object_storage[each.value].id
  force_destroy = true

  tags = local.common_tags
}
