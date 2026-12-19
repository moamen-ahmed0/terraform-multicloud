# ------------------------------------------------------------------
# Database / PostgreSQL module: outputs
# ------------------------------------------------------------------

output "database_identifier" {
  description = "PostgreSQL DB system OCID."
  value       = oci_psql_db_system.db.id
}

output "database_endpoint" {
  description = "PostgreSQL DB system primary private endpoint IP."
  value       = oci_psql_db_system.db.network_details[0].primary_db_endpoint_private_ip
}

output "database_hostname" {
  description = "PostgreSQL DB system primary endpoint FQDN (VCN DNS name)."
  value       = data.oci_psql_db_system_connection_detail.this.primary_db_endpoint[0].fqdn
}

output "database_secret_id" {
  description = "OCI Vault secret OCID that stores database credentials, host, and port."
  value       = oci_vault_secret.db_credentials.id
}
