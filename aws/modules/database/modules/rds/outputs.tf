# ------------------------------------------------------------------
# Database / RDS module: outputs
# ------------------------------------------------------------------

output "secret_arn" {
  value       = one(aws_secretsmanager_secret.rds_credentials[*].arn)
  description = "Credentials secret ARN. null for an adopted database — its credentials are left where they are."
}

output "database_identifier" {
  value       = aws_db_instance.db.identifier
  description = "RDS instance identifier"
}

output "database_endpoint" {
  value       = aws_db_instance.db.address
  description = "RDS instance endpoint"
}

output "database_port" {
  value       = aws_db_instance.db.port
  description = "RDS instance port"
}

output "database_arn" {
  value       = aws_db_instance.db.arn
  description = "RDS instance ARN"
}

output "master_username" {
  value       = aws_db_instance.db.username
  description = "RDS master username"
}

output "security_group_ids" {
  value       = local.security_group_ids
  description = "Security groups attached, created here or adopted"
}

output "subnet_group_name" {
  value       = local.subnet_group_name
  description = "Subnet group attached, created here or adopted"
}

output "parameter_group_name" {
  value       = local.parameter_group_name
  description = "Parameter group attached: created here, adopted, or the engine default"
}
