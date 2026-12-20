# ------------------------------------------------------------------
# Network example: outputs
# ------------------------------------------------------------------
output "vpc_id" {
  description = "VPC ID."
  value       = module.network.vpc_id
}

output "nat_gateway_id" {
  description = "NAT gateway ID."
  value       = module.network.nat_gateway_id
}

output "vpcep_endpoint_ids" {
  description = "Map of VPCEP endpoint IDs keyed by service name."
  value       = module.network.vpcep_endpoint_ids
}

output "vpcep_endpoint_ips" {
  description = "Map of VPCEP endpoint IP addresses keyed by service name."
  value       = module.network.vpcep_endpoint_ips
}

output "obs_bucket_endpoint_ids" {
  description = "Map containing the regional OBS gateway endpoint ID."
  value       = module.network.obs_bucket_endpoint_ids
}

output "obs_gateway_service_id" {
  description = "OBS gateway VPCEP service ID used by the network module."
  value       = module.network.obs_gateway_service_id
}

output "vpn_gateway_id" {
  description = "VPN gateway ID, or null when vpn.yaml contains no connections."
  value       = module.network.vpn_gateway_id
}

output "vpn_gateway_public_ip" {
  description = "Master gateway EIP address."
  value       = module.network.vpn_gateway_public_ip
}

output "vpn_gateway_standby_ip" {
  description = "Standby gateway EIP address."
  value       = module.network.vpn_gateway_standby_ip
}

output "vpn_connection_ids" {
  description = "VPN connection IDs keyed by vpn_name."
  value       = module.network.vpn_connection_ids
}

output "vpn_connections" {
  description = "Connection details without pre-shared keys."
  value       = module.network.vpn_connections
}

output "vpn_generated_psks" {
  description = "PSKs generated for connections vpn_shared_secrets didn't cover. Share through a secure channel."
  value       = module.network.vpn_generated_psks
  sensitive   = true
}

output "vpn_generated_psks_secret_name" {
  description = "Name of the CSMS secret containing automatically generated VPN PSKs."
  value       = module.network.vpn_generated_psks_secret_name
}
