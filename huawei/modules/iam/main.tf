# ------------------------------------------------------------------
# IAM module: resources
# ------------------------------------------------------------------

# ==================================================================
# Data Sources
# ==================================================================
data "huaweicloud_account" "current" {}

# ==================================================================
# Groups
# ==================================================================
resource "huaweicloud_identityv5_group" "this" {
  for_each = local.groups

  group_name  = each.key
  description = coalesce(each.value.description, "Group ${each.key}")

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# Users
# ==================================================================
resource "huaweicloud_identityv5_user" "this" {
  for_each = local.users

  name        = each.key
  description = coalesce(each.value.description, "User ${each.key}")
  enabled     = true
}

# ==================================================================
# Group Memberships
# ==================================================================
resource "huaweicloud_identityv5_group_membership" "this" {
  for_each = local.group_members

  group_id     = huaweicloud_identityv5_group.this[each.key].id
  user_id_list = [for user in each.value : huaweicloud_identityv5_user.this[user].id]
}

# ==================================================================
# Credential Encryption (KMS)
# ==================================================================
resource "random_id" "credentials_key_alias" {
  for_each = local.credential_users

  byte_length = 4
}

resource "huaweicloud_kms_key" "credentials" {
  for_each = local.credential_users

  region           = var.region
  key_alias        = "${local.base_name}-iam-credentials-key-${random_id.credentials_key_alias[each.key].hex}"
  key_description  = "Encrypts IAM credentials for ${each.key} in ${var.environment}"
  key_algorithm    = "AES_256"
  pending_days     = "7"
  rotation_enabled = true
  tags             = local.common_tags
}

# ==================================================================
# Programmatic Access Keys
# ==================================================================
resource "huaweicloud_identityv5_access_key" "this" {
  for_each = local.access_key_users

  user_id = huaweicloud_identityv5_user.this[each.key].id
  status  = "active"
}

resource "huaweicloud_csms_secret" "access_key" {
  for_each = local.access_key_users

  region      = var.region
  name        = "${each.key}-access-key"
  description = "Access key for user ${each.key}"
  kms_key_id  = huaweicloud_kms_key.credentials[each.key].id

  secret_text = jsonencode({
    access_key = huaweicloud_identityv5_access_key.this[each.key].access_key_id
    secret_key = huaweicloud_identityv5_access_key.this[each.key].secret_access_key
  })

  tags = local.common_tags
}

# ==================================================================
# Console Login
# ==================================================================
resource "random_password" "console" {
  for_each = local.console_login_users

  length           = 20
  min_upper        = 1
  min_lower        = 1
  min_numeric      = 1
  min_special      = 1
  override_special = "!-_"
}

resource "huaweicloud_identityv5_login_profile" "this" {
  for_each = local.console_login_users

  user_id                 = huaweicloud_identityv5_user.this[each.key].id
  password                = random_password.console[each.key].result
  password_reset_required = true
}

resource "huaweicloud_csms_secret" "console_password" {
  for_each = local.console_login_users

  region      = var.region
  name        = "${each.key}-console-password"
  description = "Console password for user ${each.key}"
  kms_key_id  = huaweicloud_kms_key.credentials[each.key].id

  secret_text = jsonencode({
    username = each.key
    password = random_password.console[each.key].result
  })

  tags = local.common_tags
}

# ==================================================================
# Policies
# ==================================================================
resource "huaweicloud_identityv5_policy" "this" {
  for_each = local.policies

  name            = "${local.base_name}-${each.key}"
  description     = coalesce(each.value.description, "IAM policy ${each.key} for ${var.environment}")
  policy_document = each.value.document

  lifecycle {
    create_before_destroy = true
  }
}

resource "huaweicloud_identityv5_policy_group_attach" "this" {
  for_each = local.group_policy_attachments

  group_id  = huaweicloud_identityv5_group.this[each.value.group].id
  policy_id = huaweicloud_identityv5_policy.this[each.value.policy].id
}

# ==================================================================
# Agencies
# ==================================================================
resource "huaweicloud_identity_agency" "this" {
  for_each = local.agencies

  name                   = each.value.name
  description            = coalesce(each.value.description, "Agency ${each.key} for ${var.environment}")
  delegated_service_name = each.value.delegated_service_name
  delegated_domain_name  = each.value.delegated_domain_name
  duration               = each.value.duration
  domain_roles           = each.value.domain_roles

  dynamic "project_role" {
    for_each = length(each.value.project_roles) > 0 ? [1] : []
    content {
      project = var.region
      roles   = each.value.project_roles
    }
  }

  lifecycle {
    precondition {
      condition     = each.value.delegated_service_name != null || each.value.delegated_domain_name != null
      error_message = "Agency ${each.key} must set either delegated_service_name or delegated_domain_name."
    }
  }
}
