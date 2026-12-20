# ------------------------------------------------------------------
# IAM module: local values
# ------------------------------------------------------------------
locals {
  iam = yamldecode(file(var.iam_file))

  account_id = coalesce(var.account_id, data.huaweicloud_account.current.id)

  groups = {
    for name, group in try(local.iam.groups, {}) : name => {
      description = try(group.description, null)
      policies    = try(group.policies, [])
    }
  }

  users = {
    for name, user in try(local.iam.users, {}) : name => {
      description   = try(user.description, null)
      email         = try(user.email, null)
      groups        = try(user.groups, [])
      access_key    = try(user.access_key, false)
      console_login = try(user.console_login, false)
    }
  }

  policy_dir = coalesce(var.policy_dir, dirname(var.iam_file))

  policies = {
    for name, policy in try(local.iam.policies, {}) : name => {
      description = try(policy.description, null)
      document = replace(
        can(policy.file) ? file("${local.policy_dir}/${policy.file}") : jsonencode(policy.document),
        "$${account_id}",
        local.account_id
      )
    }
  }

  agencies = {
    for name, agency in try(local.iam.agencies, {}) : name => {
      name                   = coalesce(try(agency.name, null), "${local.base_name}-${name}")
      description            = try(agency.description, null)
      delegated_service_name = try(agency.delegated_service_name, null)
      delegated_domain_name  = try(agency.delegated_domain_name, null)
      duration               = try(agency.duration, "FOREVER")
      project_roles          = try(agency.project_roles, [])
      domain_roles           = try(agency.domain_roles, [])
    }
  }

  group_members = {
    for group_key, group in local.groups :
    group_key => [for user_key, user in local.users : user_key if contains(user.groups, group_key)]
    if length([for user_key, user in local.users : user_key if contains(user.groups, group_key)]) > 0
  }

  group_policy_attachments = merge([
    for group_key, group in local.groups : {
      for policy_name in group.policies :
      "${group_key}:${policy_name}" => {
        group  = group_key
        policy = policy_name
      }
    }
  ]...)

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "iam"
    Team        = "platform-infrastructure"
  }

  access_key_users    = toset([for k, user in local.users : k if user.access_key])
  console_login_users = toset([for k, user in local.users : k if user.console_login])
  credential_users    = setunion(local.access_key_users, local.console_login_users)
}
