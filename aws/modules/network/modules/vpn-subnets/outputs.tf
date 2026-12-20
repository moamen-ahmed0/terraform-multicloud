# ------------------------------------------------------------------
# Network / VPN Subnets module: outputs
# ------------------------------------------------------------------

output "subnet_ids" {
  value       = { for k, s in aws_subnet.vpn_subnets : k => [s.id] }
  description = "Map of VPN partner to subnet IDs (one subnet per partner)."
}
