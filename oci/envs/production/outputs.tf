# ------------------------------------------------------------------
# Production: outputs
# ------------------------------------------------------------------

output "vcn_id" {
  description = "VCN OCID."
  value       = module.network.vcn_id
}

output "subnet_ids" {
  description = "Subnet OCIDs by name."
  value       = module.network.subnet_ids
}

output "cluster_id" {
  description = "OKE cluster OCID."
  value       = module.oke.cluster_id
}

output "cluster_endpoints" {
  description = "OKE cluster API endpoints."
  value       = module.oke.cluster_endpoints
}

output "database_endpoints" {
  description = "Database private IPs by name."
  value       = module.database.database_endpoints
}

output "database_secret_ids" {
  description = "Vault secrets with each database's credentials."
  value       = module.database.database_secret_ids
}

output "buckets" {
  description = "Object Storage buckets."
  value       = module.object_storage.buckets
}

output "cloudflare_tunnel_private_ip" {
  description = "Private IP of the Cloudflare Tunnel VM."
  value       = module.cloudflare_tunnel.private_ip
}
