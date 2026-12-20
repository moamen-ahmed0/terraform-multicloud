# ------------------------------------------------------------------
# Database / RDS module: outputs
# ------------------------------------------------------------------
output "id" {
  description = "RDS instance ID."
  value       = huaweicloud_rds_instance.this.id
}

output "name" {
  description = "RDS instance name."
  value       = huaweicloud_rds_instance.this.name
}

output "private_ip" {
  description = "RDS private IP address(es)."
  value       = huaweicloud_rds_instance.this.private_ips
}

output "status" {
  description = "RDS instance status."
  value       = huaweicloud_rds_instance.this.status
}

output "port" {
  description = "RDS database port."
  value       = huaweicloud_rds_instance.this.db[0].port
}

output "secret_id" {
  description = "CSMS secret ID holding the database credentials."
  value       = huaweicloud_csms_secret.rds_credentials.secret_id
}

output "secret_name" {
  description = "CSMS secret name holding the database credentials."
  value       = huaweicloud_csms_secret.rds_credentials.name
}
