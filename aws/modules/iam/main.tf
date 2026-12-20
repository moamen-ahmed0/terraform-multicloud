# ------------------------------------------------------------------
# IAM module: resources
# ------------------------------------------------------------------

# ==================================================================
# Data Sources
# ==================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_partition" "current" {}

# ==================================================================
# Groups
# ==================================================================

resource "aws_iam_group" "this" {
  for_each = local.groups

  name = each.key
}

# ==================================================================
# Users
# ==================================================================

resource "aws_iam_user" "this" {
  for_each = local.users

  name                 = each.key
  permissions_boundary = each.value.permissions_boundary
  force_destroy        = true

  tags = merge(local.common_tags, each.value.tags)
}

# ==================================================================
# User → Group Memberships
# ==================================================================

resource "aws_iam_user_group_membership" "this" {
  for_each = { for k, u in local.users : k => u.groups if length(u.groups) > 0 }

  user   = aws_iam_user.this[each.key].name
  groups = [for g in each.value : aws_iam_group.this[g].name]
}

# ==================================================================
# Roles
# ==================================================================

resource "aws_iam_role" "this" {
  for_each = local.roles

  name                 = each.key
  description          = each.value.description
  assume_role_policy   = local.trust_documents[each.key]
  permissions_boundary = each.value.permissions_boundary
  max_session_duration = each.value.max_session_duration

  tags = merge(local.common_tags, each.value.tags)
}

resource "aws_iam_instance_profile" "this" {
  for_each = toset([for k, r in local.roles : k if r.instance_profile])

  name = each.key
  role = aws_iam_role.this[each.key].name

  tags = merge(local.common_tags, local.roles[each.key].tags)
}

# ==================================================================
# Policies — one customer managed policy per map key
# ==================================================================

resource "aws_iam_policy" "this" {
  for_each = local.policies

  name        = each.value.name
  description = each.value.description
  policy      = local.policy_documents[each.key]

  tags = merge(local.common_tags, each.value.tags)

  lifecycle {
    create_before_destroy = true

    precondition {
      condition     = length(jsondecode(local.policy_documents[each.key]).Statement) > 0
      error_message = "Policy ${each.key} has no statements: check the JSON document referenced by its `file` key under policy_dir."
    }
  }
}

# ==================================================================
# Policy Attachments
# ==================================================================

resource "aws_iam_group_policy_attachment" "this" {
  for_each = local.group_policy_attachments

  group      = aws_iam_group.this[each.value.group].name
  policy_arn = local.policy_arn_by_ref[each.value.policy]
}

resource "aws_iam_user_policy_attachment" "this" {
  for_each = local.user_policy_attachments

  user       = aws_iam_user.this[each.value.user].name
  policy_arn = local.policy_arn_by_ref[each.value.policy]
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each = local.role_policy_attachments

  role       = aws_iam_role.this[each.value.role].name
  policy_arn = local.policy_arn_by_ref[each.value.policy]
}

# ==================================================================
# Inline Policies — live and die with the entity, not shared
# ==================================================================

resource "aws_iam_group_policy" "this" {
  for_each = local.group_inline_policies

  name   = each.value.name
  group  = aws_iam_group.this[each.value.group].name
  policy = local.inline_policy_documents[each.value.path]
}

resource "aws_iam_user_policy" "this" {
  for_each = local.user_inline_policies

  name   = each.value.name
  user   = aws_iam_user.this[each.value.user].name
  policy = local.inline_policy_documents[each.value.path]
}

resource "aws_iam_role_policy" "this" {
  for_each = local.role_inline_policies

  name   = each.value.name
  role   = aws_iam_role.this[each.value.role].name
  policy = local.inline_policy_documents[each.value.path]
}

# ==================================================================
# User Credentials — KMS encryption key
# ==================================================================

resource "aws_kms_key" "credentials" {
  count = length(local.access_key_users) + length(local.console_users) > 0 ? 1 : 0

  description             = "${var.environment} IAM credential secrets"
  enable_key_rotation     = true
  deletion_window_in_days = 7 # AWS minimum; the key only wraps regenerable credentials

  tags = merge(local.common_tags, { Name = "${local.base_name}-iam-credentials-key" })
}

resource "aws_kms_alias" "credentials" {
  count = length(local.access_key_users) + length(local.console_users) > 0 ? 1 : 0

  name          = "alias/${local.base_name}-iam-credentials"
  target_key_id = aws_kms_key.credentials[0].key_id
}

# ==================================================================
# User Credentials — Access key (programmatic access)
# ==================================================================

resource "aws_iam_access_key" "this" {
  for_each = local.access_key_users

  user = aws_iam_user.this[each.key].name
}

resource "aws_secretsmanager_secret" "access_key" {
  for_each = local.access_key_users

  name                    = "${local.base_name}/iam/${each.key}/access-key"
  description             = "Access key id + secret for ${each.key} in ${var.environment}"
  kms_key_id              = local.credentials_kms_key_id
  recovery_window_in_days = var.secret_recovery_window_days

  tags = merge(local.common_tags, { Name = "${each.key}-access-key" })
}

resource "aws_secretsmanager_secret_version" "access_key" {
  for_each = local.access_key_users

  secret_id = aws_secretsmanager_secret.access_key[each.key].id
  secret_string = jsonencode({
    user              = aws_iam_user.this[each.key].name
    access_key_id     = aws_iam_access_key.this[each.key].id
    secret_access_key = aws_iam_access_key.this[each.key].secret
    region            = local.region
  })
}

# ==================================================================
# User Credentials — Console password
# ==================================================================

resource "aws_iam_user_login_profile" "this" {
  for_each = local.console_users

  user                    = aws_iam_user.this[each.key].name
  password_length         = 20
  password_reset_required = true

  # Generated once — later changes to these settings must not roll the password
  lifecycle {
    ignore_changes = [password_length, password_reset_required]
  }
}

resource "aws_secretsmanager_secret" "console_password" {
  for_each = local.console_users

  name                    = "${local.base_name}/iam/${each.key}/console-password"
  description             = "Initial console password for ${each.key} in ${var.environment}"
  kms_key_id              = local.credentials_kms_key_id
  recovery_window_in_days = var.secret_recovery_window_days

  tags = merge(local.common_tags, { Name = "${each.key}-console-password" })
}

resource "aws_secretsmanager_secret_version" "console_password" {
  for_each = local.console_users

  secret_id = aws_secretsmanager_secret.console_password[each.key].id
  secret_string = jsonencode({
    user           = aws_iam_user.this[each.key].name
    password       = aws_iam_user_login_profile.this[each.key].password
    reset_required = true
    console_url    = "https://${local.account_id}.signin.aws.amazon.com/console"
  })
}
