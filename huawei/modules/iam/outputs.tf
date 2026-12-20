# ------------------------------------------------------------------
# IAM module: outputs
# ------------------------------------------------------------------
output "group_ids" {
  description = "Map of logical group name -> group ID"
  value       = { for k, g in huaweicloud_identityv5_group.this : k => g.id }
}

output "group_names" {
  description = "Map of logical group name -> group name"
  value       = { for k, g in huaweicloud_identityv5_group.this : k => g.group_name }
}

output "user_ids" {
  description = "Map of logical user name -> user ID"
  value       = { for k, u in huaweicloud_identityv5_user.this : k => u.id }
  sensitive   = true
}

output "user_names" {
  description = "Map of logical user name -> user name"
  value       = { for k, u in huaweicloud_identityv5_user.this : k => u.name }
}

output "policy_ids" {
  description = "Map of logical policy name -> custom policy ID"
  value       = { for k, p in huaweicloud_identityv5_policy.this : k => p.id }
}

output "policy_names" {
  description = "Map of logical policy name -> custom policy name"
  value       = { for k, p in huaweicloud_identityv5_policy.this : k => p.name }
}

output "agency_ids" {
  description = "Map of logical agency name -> agency ID"
  value       = { for k, a in huaweicloud_identity_agency.this : k => a.id }
}

output "agency_names" {
  description = "Map of logical agency name -> agency name"
  value       = { for k, a in huaweicloud_identity_agency.this : k => a.name }
}

output "credential_secret_names" {
  description = "Map of user key -> generated CSMS secret names"
  value = {
    for user in local.credential_users : user => merge(
      contains(local.access_key_users, user) ? { access_key = huaweicloud_csms_secret.access_key[user].name } : {},
      contains(local.console_login_users, user) ? { console_password = huaweicloud_csms_secret.console_password[user].name } : {},
    )
  }
}
