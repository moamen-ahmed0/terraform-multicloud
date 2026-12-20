# ------------------------------------------------------------------
# Network / NAT module: outputs
# ------------------------------------------------------------------
output "nat_gateway_id" {
  description = "ID of the created NAT gateway."
  value       = huaweicloud_nat_gateway.this.id
}

output "nat_gateway_name" {
  description = "Name of the created NAT gateway."
  value       = huaweicloud_nat_gateway.this.name
}

output "snat_rule_ids" {
  description = "Map of snat_rules key to the created SNAT rule ID."
  value       = { for k, v in huaweicloud_nat_snat_rule.this : k => v.id }
}

output "eip_id" {
  description = "ID of the EIP created by this module."
  value       = huaweicloud_vpc_eip.this.id
}

output "eip_address" {
  description = "Public IP address assigned to the EIP."
  value       = huaweicloud_vpc_eip.this.address
}
