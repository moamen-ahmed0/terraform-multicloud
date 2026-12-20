# ------------------------------------------------------------------
# Production: outputs
# ------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID."
  value       = module.network.vpc_id
}

output "subnet_ids" {
  description = "Subnet IDs by name."
  value       = module.network.subnet_ids
}

output "cluster_id" {
  description = "CCE cluster ID."
  value       = module.cce.cluster_id
}

output "cluster_endpoint" {
  description = "CCE cluster API endpoint."
  value       = module.cce.cluster_endpoint
}

output "database_private_ips" {
  description = "Database private IPs by name."
  value       = module.database.private_ips
}

output "bucket_names" {
  description = "OBS buckets."
  value       = module.obs.bucket_names
}

output "cloudflare_tunnel_private_ip" {
  description = "Private IP of the Cloudflare Tunnel VM."
  value       = module.cloudflare_tunnel.private_ip
}
