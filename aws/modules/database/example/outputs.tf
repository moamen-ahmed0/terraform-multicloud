# ------------------------------------------------------------------
# Database example: outputs
# ------------------------------------------------------------------

output "database_secrets" {
  description = "Secret ARN for each database (key = YAML key)"
  value       = module.database.database_secrets
}

output "database_endpoints" {
  description = "Endpoint address for each database"
  value       = module.database.database_endpoints
}

output "database_identifiers" {
  description = "RDS identifier for each database"
  value       = module.database.database_identifiers
}

output "database_arns" {
  description = "ARN for each database"
  value       = module.database.database_arns
}
