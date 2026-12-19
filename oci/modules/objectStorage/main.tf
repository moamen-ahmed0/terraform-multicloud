# ------------------------------------------------------------------
# Object Storage module: resources
# ------------------------------------------------------------------

# ==================================================================
# Locals
# ==================================================================

locals {

  bucket_names = toset(yamldecode(file(var.buckets_file)).buckets)
  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "objectStorage"
  }

  # Governance tags applied as OCI defined tags under the governance tag namespace (var.tag_namespace) when
  # use_defined_tags is true; when false no governance tags are applied.
  defined_tags = var.use_defined_tags ? { for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v } : {}
}

# ==================================================================
# Data Sources
# ==================================================================

data "oci_objectstorage_namespace" "this" {
  compartment_id = var.compartment_id
}

# ==================================================================
# KMS — per-bucket encryption key
# ==================================================================

resource "oci_kms_key" "object_storage" {
  for_each = local.bucket_names

  compartment_id      = var.compartment_id
  display_name        = "${each.key}-key"
  management_endpoint = var.vault_management_endpoint
  protection_mode     = "HSM"

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# IAM — allow Object Storage service to use each key
# ==================================================================

resource "oci_identity_policy" "object_storage" {
  for_each = local.bucket_names

  compartment_id = var.compartment_id
  name           = "${each.key}-policies"
  description    = "IAM policies for Object Storage bucket ${each.key} in ${var.environment}"

  statements = [
    "Allow service objectstorage-${var.region} to use keys in compartment id ${var.compartment_id} where target.key.id = '${oci_kms_key.object_storage[each.key].id}'",
  ]

  defined_tags = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# IAM propagation delay
# ==================================================================

resource "time_sleep" "iam_propagation" {
  for_each = local.bucket_names

  create_duration = "30s"
  depends_on      = [oci_identity_policy.object_storage]
}

# ==================================================================
# Object Storage Bucket
# ==================================================================

resource "oci_objectstorage_bucket" "this" {
  for_each = local.bucket_names

  compartment_id = var.compartment_id
  namespace      = data.oci_objectstorage_namespace.this.namespace
  name           = each.key

  access_type  = "NoPublicAccess"
  storage_tier = "Standard"
  versioning   = "Enabled"
  kms_key_id   = oci_kms_key.object_storage[each.key].id

  # Bucket carries ResourceType=object-storage.
  defined_tags = merge(local.defined_tags, var.use_defined_tags ? { "${var.tag_namespace}.ResourceType" = "object-storage" } : {})

  depends_on = [time_sleep.iam_propagation]
}
