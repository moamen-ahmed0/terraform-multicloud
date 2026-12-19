# ------------------------------------------------------------------
# Network / Route Tables module: outputs
# ------------------------------------------------------------------

output "route_table_ids" {
  description = "Map of route table name to OCID"
  value       = { for k, v in oci_core_route_table.this : k => v.id }
}
