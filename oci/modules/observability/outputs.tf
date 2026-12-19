# ------------------------------------------------------------------
# Observability module: outputs
# ------------------------------------------------------------------

output "bucket_names" {
  description = "Map of component -> Object Storage bucket name"
  value       = { for k, b in oci_objectstorage_bucket.this : k => b.name }
}

output "s3_endpoint" {
  description = "OCI Object Storage S3-compatible endpoint URL (point Thanos/Loki/Tempo S3 clients at this)"
  value       = "https://${data.oci_objectstorage_namespace.this.namespace}.compat.objectstorage.${var.region}.oraclecloud.com"
}

output "vault_secret_id" {
  description = "OCID of the Vault secret containing the S3 access_key / secret_key / endpoint / buckets blob"
  value       = oci_vault_secret.observability_s3.id
}

output "observability_user_name" {
  description = "Name of the IAM service user holding the Customer Secret Key"
  value       = oci_identity_user.observability.name
}

output "observability_group_name" {
  description = "Name of the IAM group authorized on the obs buckets"
  value       = oci_identity_group.observability.name
}

output "access_key_id" {
  description = "S3-compat access key id (AWS_ACCESS_KEY_ID equivalent) — non-sensitive"
  value       = oci_identity_customer_secret_key.observability.id
}

output "otel_collector_app_bearer_token_secret_id" {
  description = "OCID of the Vault secret holding the application-side OTel collector bearer token"
  value       = oci_vault_secret.otel_collector_app_bearer_token.id
}

output "otel_collector_backend_bearer_token_secret_id" {
  description = "OCID of the Vault secret holding the backend-side OTel collector bearer token"
  value       = oci_vault_secret.otel_collector_backend_bearer_token.id
}

output "grafana_oncall_secret_id" {
  description = "OCID of the Vault secret bundling SECRET_KEY / MIRAGE_SECRET_KEY / DB / queue creds for Grafana OnCall"
  value       = oci_vault_secret.grafana_oncall.id
}

output "grafana_admin_secret_id" {
  description = "OCID of the Vault secret holding the Grafana admin username / password"
  value       = oci_vault_secret.grafana_admin.id
}
