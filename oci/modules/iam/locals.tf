# ------------------------------------------------------------------
# IAM module: local values
# ------------------------------------------------------------------

locals {

  # Where groups, users, dynamic groups and policies are created (the tenancy root when tenancy_id is set)
  identity_compartment_id = coalesce(var.tenancy_id, var.compartment_id)

  # Load the whole IAM config from the YAML file
  iam = yamldecode(file(var.iam_file))

  # IAM groups from YAML, with defaults for optional fields
  groups = {
    for name, g in try(local.iam.groups, {}) : name => {
      description = try(g.description, null)
    }
  }

  # IAM users from YAML — credential flags (api_key, auth_token, ...) default to off
  users = {
    for name, u in try(local.iam.users, {}) : name => {
      description         = try(u.description, null)
      email               = try(u.email, null)
      groups              = try(u.groups, [])
      api_key             = try(u.api_key, false)
      auth_token          = try(u.auth_token, false)
      customer_secret_key = try(u.customer_secret_key, false)
      disable_console     = try(u.disable_console, true)
    }
  }

  # Dynamic groups — ${compartment_id} in matching rules is filled in here
  dynamic_groups = {
    for name, d in try(local.iam.dynamic_groups, {}) : name => {
      description   = try(d.description, null)
      matching_rule = replace(d.matching_rule, "$${compartment_id}", var.compartment_id)
    }
  }

  # Policies — ${compartment_id} in statements is filled in here
  policies = {
    for name, p in try(local.iam.policies, {}) : name => {
      statements     = [for s in p.statements : replace(s, "$${compartment_id}", var.compartment_id)]
      description    = try(p.description, null)
      compartment_id = try(p.compartment_id, null)
    }
  }

  # Flatten users x their groups into one membership per pair
  user_group_memberships = merge([
    for user_key, user in local.users : {
      for group_key in user.groups :
      "${user_key}:${group_key}" => {
        user  = user_key
        group = group_key
      }
    }
  ]...)

  # Tags applied to every resource this module creates
  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "iam"
  }

  # Governance tags applied as OCI defined tags under the governance tag namespace (var.tag_namespace) when
  # use_defined_tags is true; when false no governance tags are applied.
  defined_tags = var.use_defined_tags ? { for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v } : {}

  # Per-feature sets of user keys that opted in
  api_key_users          = toset([for k, u in local.users : k if u.api_key])
  auth_token_users       = toset([for k, u in local.users : k if u.auth_token])
  secret_key_users       = toset([for k, u in local.users : k if u.customer_secret_key])
  console_disabled_users = toset([for k, u in local.users : k if u.disable_console])

  # Any credential feature enabled => provision the encryption key + secrets
  credentials_enabled = length(setunion(
    local.api_key_users, local.auth_token_users, local.secret_key_users
  )) > 0

  # Object Storage namespace used to build OCIR usernames for auth-token users
  namespace = var.namespace != null ? var.namespace : one(data.oci_objectstorage_namespace.this[*].namespace)
}
