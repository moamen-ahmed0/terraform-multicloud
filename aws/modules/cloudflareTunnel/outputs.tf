# ------------------------------------------------------------------
# Cloudflare Tunnel module: outputs
# ------------------------------------------------------------------

output "instance_id" {
  description = "ID of the connector instance. Connect with: aws ssm start-session --target <id>"
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "Private IPv4 address of the connector."
  value       = aws_instance.this.private_ip
}

output "security_group_id" {
  description = "ID of the connector security group."
  value       = aws_security_group.this.id
}

output "iam_role_name" {
  description = "IAM role of the connector."
  value       = aws_iam_role.this.name
}

output "token_secret_name" {
  description = "Secrets Manager secret that holds the Cloudflare Tunnel token."
  value       = aws_secretsmanager_secret.token.name
}

output "kms_key_arn" {
  description = "KMS key used by the token secret and the root volume."
  value       = aws_kms_key.this.arn
}
