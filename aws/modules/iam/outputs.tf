# ------------------------------------------------------------------
# IAM module: outputs
# ------------------------------------------------------------------

output "group_names" {
  description = "Map of group key -> group name."
  value       = { for k, v in aws_iam_group.this : k => v.name }
}

output "group_arns" {
  description = "Map of group key -> group ARN."
  value       = { for k, v in aws_iam_group.this : k => v.arn }
}

output "user_names" {
  description = "Map of user key -> user name."
  value       = { for k, v in aws_iam_user.this : k => v.name }
}

output "user_arns" {
  description = "Map of user key -> user ARN."
  value       = { for k, v in aws_iam_user.this : k => v.arn }
}

output "role_names" {
  description = "Map of role key -> role name."
  value       = { for k, v in aws_iam_role.this : k => v.name }
}

output "role_arns" {
  description = "Map of role key -> role ARN. Use these as the audience of an EKS service account annotation or an EC2 assume-role."
  value       = { for k, v in aws_iam_role.this : k => v.arn }
}

output "instance_profile_names" {
  description = "Map of role key -> instance profile name, for roles with instance_profile enabled."
  value       = { for k, v in aws_iam_instance_profile.this : k => v.name }
}

output "policy_names" {
  description = "Map of policy key -> policy name (prefixed with the environment)."
  value       = { for k, v in aws_iam_policy.this : k => v.name }
}

output "policy_arns" {
  description = "Map of policy key -> policy ARN."
  value       = { for k, v in aws_iam_policy.this : k => v.arn }
}

output "credentials_kms_key_arn" {
  description = "ARN of the KMS key encrypting the credential secrets. Null when no user enables a credential feature and no key was supplied."
  value       = local.credentials_kms_key_id
}

output "credential_secret_names" {
  description = "Map of user key -> { credential type -> Secrets Manager secret name } for generated credentials. Fetch with: aws secretsmanager get-secret-value --secret-id <name>."
  value = {
    for user in toset(concat(
      tolist(local.access_key_users),
      tolist(local.console_users),
      )) : user => merge(
      contains(local.access_key_users, user) ? { access_key = aws_secretsmanager_secret.access_key[user].name } : {},
      contains(local.console_users, user) ? { console_password = aws_secretsmanager_secret.console_password[user].name } : {},
    )
  }
}
