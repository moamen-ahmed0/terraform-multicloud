# ------------------------------------------------------------------
# Database example: outputs
# ------------------------------------------------------------------
output "database_instances" {
  description = "Details of created RDS database instances (id, name, private_ip, status, port)."
  value       = module.database.instances
}

output "database_private_ips" {
  description = "Map of database instance keys to private IP addresses."
  value       = module.database.private_ips
}

output "database1_endpoint" {
  description = "The private IP address of database1."
  value       = try(module.database.private_ips["database1"], null)
}

output "database2_endpoint" {
  description = "The private IP address of database2."
  value       = try(module.database.private_ips["database2"], null)
}

output "database_secret_ids" {
  description = "Map of database instance keys to the CSMS secret ID holding their credentials."
  value       = module.database.secret_ids
}
