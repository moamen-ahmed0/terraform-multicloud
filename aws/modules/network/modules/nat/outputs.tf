# ------------------------------------------------------------------
# Network / NAT module: outputs
# ------------------------------------------------------------------

output "nat_gateway_id" {
  description = "ID of the NAT Gateway."
  value       = aws_nat_gateway.nat.id
}

output "nat_eip_id" {
  description = "Allocation ID of the NAT Elastic IP."
  value       = aws_eip.nat_eip.id
}
