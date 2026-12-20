# ------------------------------------------------------------------
# Network / Route Tables module: outputs
# ------------------------------------------------------------------

output "route_table_ids" {
  description = "Map of route table name to ID"
  value       = { for k, v in aws_route_table.this : k => v.id }
}
