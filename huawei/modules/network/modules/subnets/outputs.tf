# ------------------------------------------------------------------
# Network / Subnets module: outputs
# ------------------------------------------------------------------
output "subnet_ids" {
  description = "Map of subnet name to subnet ID."
  value       = { for k, v in huaweicloud_vpc_subnet.this : k => v.id }
}

output "subnet_cidrs" {
  description = "Map of subnet name to CIDR."
  value       = { for k, v in huaweicloud_vpc_subnet.this : k => v.cidr }
}

output "network_acl_ids" {
  description = "Map of tier (private/public) to network ACL ID. Null when the tier has no subnets."
  value = {
    private = try(huaweicloud_vpc_network_acl.private[0].id, null)
    public  = try(huaweicloud_vpc_network_acl.public[0].id, null)
  }
}
