# ------------------------------------------------------------------
# Database module: outputs
# ------------------------------------------------------------------

output "database_secrets" {
  description = "Secret ARN per database. null for an adopted database — its credentials are left where they are."
  value = {
    for k, v in module.rds : k => v.secret_arn
  }
}

output "database_identifiers" {
  description = "RDS identifier per database"
  value = {
    for k, v in module.rds : k => v.database_identifier
  }
}

output "database_endpoints" {
  description = "Endpoint address per database"
  value = {
    for k, v in module.rds : k => v.database_endpoint
  }
}

output "database_arns" {
  description = "ARN per database"
  value = {
    for k, v in module.rds : k => v.database_arn
  }
}

output "database_master_usernames" {
  description = "Master username per database"
  value = {
    for k, v in module.rds : k => v.master_username
  }
}
