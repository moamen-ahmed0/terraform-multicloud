# ------------------------------------------------------------------
# Network module: outputs
# ------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID."
  value       = module.vpc.vpc_id
}

output "subnet_ids" {
  description = "Map of subnet name to its subnet IDs (one per availability zone)."
  value = {
    for net_key, net in local.networks : net_key => [
      for i, netnum in net.netnums : module.subnets.subnet_ids["${net_key}-${i}"]
    ]
  }
}

output "vpn_subnet_ids" {
  description = "Map of VPN peer to its subnet IDs."
  value       = module.vpn_subnets.subnet_ids
}

output "nat_gateway_id" {
  description = "NAT gateway ID."
  value       = module.nat.nat_gateway_id
}

output "s3_vpc_endpoint_id" {
  description = "S3 gateway VPC endpoint ID (null if not created)."
  value       = var.create_s3_vpc_endpoint ? aws_vpc_endpoint.s3[0].id : null
}

output "route_table_ids" {
  description = "Map of route table name to ID."
  value       = module.route_tables.route_table_ids
}

output "internet_gateway_id" {
  description = "Internet gateway ID."
  value       = module.vpc.internet_gateway_id
}

output "vpn_gateway_id" {
  description = "VPN gateway ID."
  value       = module.vpc.vpn_gateway_id
}
