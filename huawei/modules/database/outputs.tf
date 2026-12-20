# ------------------------------------------------------------------
# Database module: outputs
# ------------------------------------------------------------------
output "instances" {
  description = "RDS instances details map."
  value = {
    for k, v in module.rds : k => {
      id         = v.id
      name       = v.name
      private_ip = v.private_ip
      status     = v.status
      port       = v.port
    }
  }
}

output "ids" {
  description = "Map of instance names to RDS IDs."
  value       = { for k, v in module.rds : k => v.id }
}

output "private_ips" {
  description = "Map of instance names to private IPs."
  value       = { for k, v in module.rds : k => v.private_ip }
}

output "secret_ids" {
  description = "Map of instance names to the CSMS secret ID holding their credentials."
  value       = { for k, v in module.rds : k => v.secret_id }
}

output "secret_names" {
  description = "Map of instance names to the CSMS secret name holding their credentials."
  value       = { for k, v in module.rds : k => v.secret_name }
}
