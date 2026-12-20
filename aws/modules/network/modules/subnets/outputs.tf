# ------------------------------------------------------------------
# Network / Subnets module: outputs
# ------------------------------------------------------------------

output "subnet_ids" {
  description = "Map of subnet key (\"<network>-<index>\") to subnet ID"
  value       = { for k, v in aws_subnet.this : k => v.id }
}
