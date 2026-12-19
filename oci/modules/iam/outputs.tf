# ------------------------------------------------------------------
# IAM module: outputs
# ------------------------------------------------------------------

output "group_ids" {
  description = "Map of group key -> group OCID."
  value = {
    for k, v in oci_identity_group.this : k => v.id
  }
}

output "group_names" {
  description = "Map of group key -> group name."
  value = {
    for k, v in oci_identity_group.this : k => v.name
  }
}

output "user_ids" {
  description = "Map of user key -> user OCID."
  value = {
    for k, v in oci_identity_user.this : k => v.id
  }
}

output "user_names" {
  description = "Map of user key -> user name."
  value = {
    for k, v in oci_identity_user.this : k => v.name
  }
}

output "dynamic_group_ids" {
  description = "Map of dynamic group key -> dynamic group OCID."
  value = {
    for k, v in oci_identity_dynamic_group.this : k => v.id
  }
}

output "dynamic_group_names" {
  description = "Map of dynamic group key -> dynamic group name."
  value = {
    for k, v in oci_identity_dynamic_group.this : k => v.name
  }
}

output "policy_ids" {
  description = "Map of policy key -> policy OCID."
  value = {
    for k, v in oci_identity_policy.this : k => v.id
  }
}

output "policy_names" {
  description = "Map of policy key -> policy name."
  value = {
    for k, v in oci_identity_policy.this : k => v.name
  }
}

output "credential_secret_names" {
  description = "Map of user key -> { credential type -> Vault secret name } for generated credentials. Fetch with: oci vault secret-bundle get-secret-bundle-by-name."
  value = {
    for user in toset(concat(
      tolist(local.api_key_users),
      tolist(local.auth_token_users),
      tolist(local.secret_key_users),
      )) : user => merge(
      contains(local.api_key_users, user) ? { api_key = oci_vault_secret.api_key[user].secret_name } : {},
      contains(local.auth_token_users, user) ? { auth_token = oci_vault_secret.auth_token[user].secret_name } : {},
      contains(local.secret_key_users, user) ? { customer_secret_key = oci_vault_secret.customer_secret_key[user].secret_name } : {},
    )
  }
}
