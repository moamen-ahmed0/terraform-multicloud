# ------------------------------------------------------------------
# IAM module: resources
# ------------------------------------------------------------------

# ==================================================================
# Data Sources
# ==================================================================

# Get the Object Storage namespace only when needed.
data "oci_objectstorage_namespace" "this" {
  count          = length(local.auth_token_users) > 0 && var.namespace == null ? 1 : 0
  compartment_id = var.compartment_id
}

# ==================================================================
# Groups
# ==================================================================

resource "oci_identity_group" "this" {
  for_each = local.groups

  compartment_id = local.identity_compartment_id
  name           = each.key
  description    = coalesce(each.value.description, "Group ${each.key}")
  defined_tags   = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# Users
# ==================================================================

resource "oci_identity_user" "this" {
  for_each = local.users

  compartment_id = local.identity_compartment_id
  name           = each.key
  description    = coalesce(each.value.description, "User ${each.key}")
  email          = coalesce(each.value.email, "platform@example.com")
  defined_tags   = local.defined_tags
}

# ==================================================================
# User Capabilities — disable console password login
# ==================================================================

resource "oci_identity_user_capabilities_management" "this" {
  for_each = local.console_disabled_users

  user_id                  = oci_identity_user.this[each.key].id
  can_use_console_password = false
}

# ==================================================================
# User Credentials — KMS encryption key (only when a feature is enabled)
# ==================================================================

resource "oci_kms_key" "credentials" {
  count = local.credentials_enabled ? 1 : 0

  compartment_id      = var.compartment_id
  display_name        = "${local.base_name}-iam-credentials-key"
  management_endpoint = var.vault_management_endpoint
  protection_mode     = "HSM"

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  defined_tags = local.defined_tags

  lifecycle {
    precondition {
      condition     = var.vault_id != null && var.vault_management_endpoint != null
      error_message = "vault_id and vault_management_endpoint are required when any user enables a credential feature (api_key/auth_token/customer_secret_key)."
    }
  }
}

# ==================================================================
# User Credentials — API signing key (RSA; private key stored in Vault)
# ==================================================================

resource "tls_private_key" "api_key" {
  for_each  = local.api_key_users
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "oci_identity_api_key" "this" {
  for_each = local.api_key_users

  user_id   = oci_identity_user.this[each.key].id
  key_value = tls_private_key.api_key[each.key].public_key_pem
}

resource "oci_vault_secret" "api_key" {
  for_each = local.api_key_users

  compartment_id = var.compartment_id
  vault_id       = var.vault_id
  key_id         = oci_kms_key.credentials[0].id
  secret_name    = "${each.key}-api-key"
  description    = "API config (user, fingerprint, tenancy, region, private key) for ${each.key} in ${var.environment}"

  secret_content {
    content_type = "BASE64"
    content = base64encode(replace(replace(replace(jsonencode({
      user        = oci_identity_user.this[each.key].id
      fingerprint = oci_identity_api_key.this[each.key].fingerprint
      tenancy     = split("/", oci_identity_api_key.this[each.key].id)[0]
      region      = var.region
      key_file    = tls_private_key.api_key[each.key].private_key_pem
    }), "\\u003c", "<"), "\\u003e", ">"), "\\u0026", "&"))
    stage = "CURRENT"
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# User Credentials — Auth token (e.g. OCIR docker login)
# ==================================================================

resource "oci_identity_auth_token" "this" {
  for_each = local.auth_token_users

  user_id     = oci_identity_user.this[each.key].id
  description = "${var.environment} auth token for ${each.key}"
}

resource "oci_vault_secret" "auth_token" {
  for_each = local.auth_token_users

  compartment_id = var.compartment_id
  vault_id       = var.vault_id
  key_id         = oci_kms_key.credentials[0].id
  secret_name    = "${each.key}-auth-token"
  description    = "OCIR username + auth token for ${each.key} in ${var.environment}"

  secret_content {
    content_type = "BASE64"
    content = base64encode(replace(replace(replace(jsonencode({
      username   = "${local.namespace}/${each.key}"
      auth_token = oci_identity_auth_token.this[each.key].token
    }), "\\u003c", "<"), "\\u003e", ">"), "\\u0026", "&"))
    stage = "CURRENT"
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# User Credentials — Customer secret key (S3-compatible access)
# ==================================================================

resource "oci_identity_customer_secret_key" "this" {
  for_each = local.secret_key_users

  user_id      = oci_identity_user.this[each.key].id
  display_name = "${each.key}-secret-key"
}

resource "oci_vault_secret" "customer_secret_key" {
  for_each = local.secret_key_users

  compartment_id = var.compartment_id
  vault_id       = var.vault_id
  key_id         = oci_kms_key.credentials[0].id
  secret_name    = "${each.key}-customer-secret-key"
  description    = "S3-compatible access key for ${each.key} in ${var.environment}"

  secret_content {
    content_type = "BASE64"
    content = base64encode(replace(replace(replace(jsonencode({
      access_key = oci_identity_customer_secret_key.this[each.key].id
      secret_key = oci_identity_customer_secret_key.this[each.key].key
    }), "\\u003c", "<"), "\\u003e", ">"), "\\u0026", "&"))
    stage = "CURRENT"
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# User → Group Memberships
# ==================================================================

resource "oci_identity_user_group_membership" "this" {
  for_each = local.user_group_memberships

  user_id  = oci_identity_user.this[each.value.user].id
  group_id = oci_identity_group.this[each.value.group].id
}

# ==================================================================
# Dynamic Groups
# ==================================================================

resource "oci_identity_dynamic_group" "this" {
  for_each = local.dynamic_groups

  compartment_id = local.identity_compartment_id
  name           = each.key
  description    = coalesce(each.value.description, "Dynamic group for ${each.key}")
  matching_rule  = each.value.matching_rule
  defined_tags   = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# Policies — one resource per map key
# ==================================================================

resource "oci_identity_policy" "this" {
  for_each = local.policies

  compartment_id = coalesce(each.value.compartment_id, local.identity_compartment_id)
  name           = "${local.base_name}-${each.key}"
  description    = coalesce(each.value.description, "IAM policy ${each.key} for ${var.environment}")
  statements     = each.value.statements
  defined_tags   = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }

  # Groups/dynamic-groups referenced by name in statements must exist first
  depends_on = [
    oci_identity_group.this,
    oci_identity_dynamic_group.this,
  ]
}
