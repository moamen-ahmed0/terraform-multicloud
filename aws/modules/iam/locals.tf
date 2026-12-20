# ------------------------------------------------------------------
# IAM module: local values
# ------------------------------------------------------------------

locals {

  # IAM config from YAML; `file:` / `trust_file:` are paths inside ./policies next to it
  iam        = yamldecode(file(var.iam_file))
  policy_dir = "${dirname(var.iam_file)}/policies"

  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.region
  partition  = data.aws_partition.current.partition

  # ==================================================================
  # Entities
  # ==================================================================

  # IAM groups — AWS groups take no description or tags, so the YAML `description` is documentation only
  groups = {
    for name, g in try(local.iam.groups, {}) : name => {
      policies        = try(g.policies, [])
      inline_policies = try(g.inline_policies, {})
    }
  }

  # IAM users — credential flags default to off; `description` becomes a tag (AWS users have no such field)
  users = {
    for name, u in try(local.iam.users, {}) : name => {
      groups               = try(u.groups, [])
      policies             = try(u.policies, [])
      inline_policies      = try(u.inline_policies, {})
      access_key           = try(u.access_key, false)
      console_access       = try(u.console_access, false)
      permissions_boundary = try(u.permissions_boundary, null)
      tags = merge(
        { Description = try(u.description, "User ${name}") },
        try(u.tags, {}),
      )
    }
  }

  # IAM roles — the AWS counterpart of OCI dynamic groups: workloads assume a role
  roles = {
    for name, r in try(local.iam.roles, {}) : name => {
      description          = try(r.description, "Role ${name} for ${var.environment}")
      policies             = try(r.policies, [])
      inline_policies      = try(r.inline_policies, {})
      max_session_duration = try(r.max_session_duration, 3600)
      permissions_boundary = try(r.permissions_boundary, null)
      instance_profile     = try(r.instance_profile, false)
      tags                 = try(r.tags, {})
    }
  }

  # Customer managed policies; the documents live in local.policy_documents
  policies = {
    for name, p in try(local.iam.policies, {}) : name => {
      description = try(p.description, "IAM policy ${name} for ${var.environment}")
      tags        = try(p.tags, {})

      # Defaults to "<environment>-<key>". Set `name:` only to adopt a policy
      # that already exists under a name the convention cannot produce —
      # renaming a policy changes its ARN, which breaks whatever references it.
      name = try(p.name, "${local.base_name}-${name}")
    }
  }

  # ==================================================================
  # Documents — ${account_id}, ${region}, ${partition}, ${environment} substituted (${aws:username} untouched)
  # ==================================================================

  policy_documents = {
    for name, p in try(local.iam.policies, {}) : name => replace(replace(replace(replace(
      file("${local.policy_dir}/${p.file}"),
      "$${account_id}", local.account_id),
      "$${region}", local.region),
      "$${partition}", local.partition),
    "$${environment}", var.environment)
  }

  # Inline policy documents, keyed by file path so a file shared by two entities is read once
  inline_policy_documents = {
    for path in toset(flatten([
      [for g in values(local.groups) : values(g.inline_policies)],
      [for u in values(local.users) : values(u.inline_policies)],
      [for r in values(local.roles) : values(r.inline_policies)],
      ])) : path => replace(replace(replace(replace(
        file("${local.policy_dir}/${path}"),
      "$${account_id}", local.account_id),
      "$${region}", local.region),
      "$${partition}", local.partition),
    "$${environment}", var.environment)
  }

  trust_documents = {
    for name, r in try(local.iam.roles, {}) : name => replace(replace(replace(replace(
      file("${local.policy_dir}/${r.trust_file}"),
      "$${account_id}", local.account_id),
      "$${region}", local.region),
      "$${partition}", local.partition),
    "$${environment}", var.environment)
  }

  # ==================================================================
  # Policy attachments
  # ==================================================================

  # A policy reference is a key of `policies:`, a full ARN, or a bare AWS managed policy name
  policy_arn_by_ref = {
    for ref in toset(flatten([
      [for g in values(local.groups) : g.policies],
      [for u in values(local.users) : u.policies],
      [for r in values(local.roles) : r.policies],
      ])) : ref => (
      contains(keys(local.policies), ref) ? aws_iam_policy.this[ref].arn :
      startswith(ref, "arn:") ? ref :
      "arn:${local.partition}:iam::aws:policy/${ref}"
    )
  }

  # One attachment per (entity, policy reference) pair, keyed "<entity>:<ref>"
  group_policy_attachments = {
    for a in flatten([
      for key, group in local.groups : [
        for ref in group.policies : { id = "${key}:${ref}", group = key, policy = ref }
      ]
    ]) : a.id => a
  }

  user_policy_attachments = {
    for a in flatten([
      for key, user in local.users : [
        for ref in user.policies : { id = "${key}:${ref}", user = key, policy = ref }
      ]
    ]) : a.id => a
  }

  role_policy_attachments = {
    for a in flatten([
      for key, role in local.roles : [
        for ref in role.policies : { id = "${key}:${ref}", role = key, policy = ref }
      ]
    ]) : a.id => a
  }

  # ==================================================================
  # Inline policies — embedded in one entity, keyed "<entity>:<policy name>"
  # ==================================================================

  group_inline_policies = {
    for p in flatten([
      for key, group in local.groups : [
        for name, path in group.inline_policies : { id = "${key}:${name}", group = key, name = name, path = path }
      ]
    ]) : p.id => p
  }

  user_inline_policies = {
    for p in flatten([
      for key, user in local.users : [
        for name, path in user.inline_policies : { id = "${key}:${name}", user = key, name = name, path = path }
      ]
    ]) : p.id => p
  }

  role_inline_policies = {
    for p in flatten([
      for key, role in local.roles : [
        for name, path in role.inline_policies : { id = "${key}:${name}", role = key, name = name, path = path }
      ]
    ]) : p.id => p
  }

  # ==================================================================
  # Credentials
  # ==================================================================

  # Per-feature sets of user keys that opted in
  access_key_users = toset([for k, u in local.users : k if u.access_key])
  console_users    = toset([for k, u in local.users : k if u.console_access])

  # KMS key for the credential secrets; null when no user enables a credential feature
  credentials_kms_key_id = one(aws_kms_key.credentials[*].arn)

  # ==================================================================
  # Tags
  # ==================================================================

  # Tags applied to every taggable resource this module creates
  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "iam"
  }
}
