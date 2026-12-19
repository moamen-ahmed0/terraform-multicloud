# ------------------------------------------------------------------
# Database example: outputs
# ------------------------------------------------------------------

output "database_identifiers" {
  value = module.database.database_identifiers
}

output "database_endpoints" {
  value = module.database.database_endpoints
}
