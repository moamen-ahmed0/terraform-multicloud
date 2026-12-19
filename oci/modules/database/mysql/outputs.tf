# ------------------------------------------------------------------
# Database / MySQL module: outputs
# ------------------------------------------------------------------

output "database_identifier" {
  description = "MySQL DB system OCID."
  value       = oci_mysql_mysql_db_system.db.id
}

output "database_endpoint" {
  description = "MySQL DB system private IP address."
  value       = oci_mysql_mysql_db_system.db.ip_address
}

output "database_hostname" {
  description = "MySQL DB system internal FQDN (VCN DNS name)."
  value       = oci_mysql_mysql_db_system.db.endpoints[0].hostname
}

output "database_secret_id" {
  description = "OCI Vault secret OCID that stores database credentials, host, and port."
  value       = oci_vault_secret.db_credentials.id
}

output "read_replica_identifier" {
  description = "Read replica OCID, or null when none is configured."
  value       = one(oci_mysql_replica.read[*].id)
}

output "read_replica_endpoint" {
  description = "Read replica private IP address, or null when none is configured."
  value       = one(oci_mysql_replica.read[*].ip_address)
}
