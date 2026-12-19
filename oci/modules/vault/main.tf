# ------------------------------------------------------------------
# Vault module: resources
# ------------------------------------------------------------------

# ==================================================================
# Locals
# ==================================================================

locals {
  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "vault"
  }

  # Governance tags applied as OCI defined tags under the governance tag namespace (var.tag_namespace) when
  # use_defined_tags is true; when false no governance tags are applied.
  defined_tags = var.use_defined_tags ? { for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v } : {}
}

# ==================================================================
# KMS Vault
# ==================================================================

resource "oci_kms_vault" "this" {
  compartment_id = var.compartment_id
  display_name   = "${local.base_name}-kms-vault"
  vault_type     = "DEFAULT"
  defined_tags   = local.defined_tags
}

# ==================================================================
# Vault DNS propagation delay
# ==================================================================
# Wait for the Vault endpoint to become resolvable before creating keys.

resource "time_sleep" "wait_for_vault" {
  create_duration = "180s"
  depends_on      = [oci_kms_vault.this]

  triggers = {
    management_endpoint = oci_kms_vault.this.management_endpoint
    vault_id            = oci_kms_vault.this.id
  }
}

# ==================================================================
# KMS Keys
# ==================================================================

resource "oci_kms_key" "workload" {
  for_each = var.workload_keys

  compartment_id      = var.compartment_id
  display_name        = "${local.base_name}-${each.value}"
  management_endpoint = time_sleep.wait_for_vault.triggers["management_endpoint"]
  protection_mode     = "HSM"

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  defined_tags = local.defined_tags
}
