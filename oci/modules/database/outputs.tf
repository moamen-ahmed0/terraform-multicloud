# ------------------------------------------------------------------
# Database module: outputs
# ------------------------------------------------------------------

output "database_identifiers" {
  description = "Map of DB system OCIDs keyed by database name (mysql + postgresql)."
  value = merge(
    { for k, v in module.mysql : k => v.database_identifier },
    { for k, v in module.postgresql : k => v.database_identifier },
  )
}

output "database_endpoints" {
  description = "Map of DB system private IPs keyed by database name (mysql + postgresql)."
  value = merge(
    { for k, v in module.mysql : k => v.database_endpoint },
    { for k, v in module.postgresql : k => v.database_endpoint },
  )
}

output "database_hostnames" {
  description = "Map of DB system internal FQDNs keyed by database name. MySQL returns its VCN DNS name; PostgreSQL falls back to its private IP (no DNS name on OCI)."
  value = merge(
    { for k, v in module.mysql : k => v.database_hostname },
    { for k, v in module.postgresql : k => v.database_hostname },
  )
}

output "read_replica_endpoints" {
  description = "Map of MySQL read replica private IPs keyed by database name; only databases with a read replica appear. Connect with the same credentials as the source DB system."
  value       = { for k, v in module.mysql : k => v.read_replica_endpoint if v.read_replica_endpoint != null }
}

output "read_replica_identifiers" {
  description = "Map of MySQL read replica OCIDs keyed by database name; only databases with a read replica appear."
  value       = { for k, v in module.mysql : k => v.read_replica_identifier if v.read_replica_identifier != null }
}

output "database_secret_ids" {
  description = "Map of OCI Vault secret OCIDs (with credentials, host, port) keyed by database name (mysql + postgresql)."
  value = merge(
    { for k, v in module.mysql : k => v.database_secret_id },
    { for k, v in module.postgresql : k => v.database_secret_id },
  )
}
