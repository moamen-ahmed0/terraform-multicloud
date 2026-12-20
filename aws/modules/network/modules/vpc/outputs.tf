# ------------------------------------------------------------------
# Network / VPC module: outputs
# ------------------------------------------------------------------

output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.vpc.id
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway."
  value       = aws_internet_gateway.igw.id
}

output "vpn_gateway_id" {
  description = "ID of the VPN Gateway (VPG)."
  value       = aws_vpn_gateway.vpn_gw.id
}

output "default_security_group_id" {
  description = "ID of the module-managed default security group."
  value       = aws_security_group.default.id
}
