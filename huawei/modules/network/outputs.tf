# ------------------------------------------------------------------
# Network module: outputs
# ------------------------------------------------------------------
output "vpc_id" {
  description = "ID of the created VPC."
  value       = module.vpc.vpc_id
}

output "vpc_name" {
  description = "Name of the created VPC."
  value       = module.vpc.vpc_name
}

output "vpc_cidr" {
  description = "CIDR block of the created VPC."
  value       = module.vpc.vpc_cidr
}

output "vpc_flow_log_id" {
  description = "ID of the VPC flow log."
  value       = module.vpc.flow_log_id
}

output "vpc_flow_log_group_id" {
  description = "ID of the LTS log group receiving flow logs."
  value       = module.vpc.flow_log_group_id
}

output "vpc_flow_log_stream_id" {
  description = "ID of the LTS log stream receiving flow logs."
  value       = module.vpc.flow_log_stream_id
}

output "subnet_ids" {
  description = "Map of subnet names to their IDs."
  value       = module.subnets.subnet_ids
}


output "subnet_cidrs" {
  description = "Map of subnet names to their CIDR blocks."
  value       = module.subnets.subnet_cidrs
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway."
  value       = module.nat.nat_gateway_id
}

output "nat_gateway_name" {
  description = "Name of the NAT gateway."
  value       = module.nat.nat_gateway_name
}

output "nat_eip_address" {
  description = "Public IP address of the EIP attached to the NAT gateway."
  value       = module.nat.eip_address
}

output "nat_eip_id" {
  description = "ID of the EIP attached to the NAT gateway."
  value       = module.nat.eip_id
}

output "nat_snat_rule_ids" {
  description = "Map of SNAT rule names to their IDs."
  value       = module.nat.snat_rule_ids
}

output "vpcep_endpoint_ids" {
  description = "Map of VPCEP endpoint IDs keyed by service name."
  value       = module.vpcep.endpoint_ids
}

output "vpcep_endpoint_ips" {
  description = "Map of VPCEP endpoint IP addresses keyed by service name."
  value       = module.vpcep.endpoint_ips
}

output "obs_bucket_endpoint_ids" {
  description = "Map containing the regional OBS gateway endpoint ID."
  value       = module.vpcep.obs_bucket_endpoint_ids
}

output "obs_gateway_service_id" {
  description = "OBS gateway VPCEP service ID used by the child module."
  value       = module.vpcep.obs_gateway_service_id
}

output "vpn_gateway_id" {
  description = "VPN gateway ID, or null when vpn.yaml contains no connections."
  value       = module.vpn.gateway_id
}

output "vpn_gateway_public_ip" {
  description = "Master gateway EIP address."
  value       = module.vpn.gateway_master_eip
}

output "vpn_gateway_standby_ip" {
  description = "Standby gateway EIP address."
  value       = module.vpn.gateway_standby_eip
}

output "vpn_connection_ids" {
  description = "VPN connection IDs keyed by vpn_name."
  value       = module.vpn.connection_ids
}

output "vpn_connections" {
  description = "Connection details without pre-shared keys."
  value       = module.vpn.connections
}

output "vpn_generated_psks" {
  description = "PSKs generated for connections vpn_shared_secrets didn't cover, keyed by connection name. Empty for any key you supplied. Share through a secure channel."
  value       = { for key, pw in random_password.vpn_psk : key => pw.result }
  sensitive   = true
}

output "vpn_generated_psks_secret_name" {
  description = "Name of the CSMS secret containing automatically generated VPN PSKs, or null when no PSKs were generated."
  value       = try(huaweicloud_csms_secret.vpn_generated_psks[0].name, null)
}
