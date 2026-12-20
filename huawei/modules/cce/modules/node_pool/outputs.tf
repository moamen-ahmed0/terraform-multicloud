# ------------------------------------------------------------------
# CCE / Node Pool module: outputs
# ------------------------------------------------------------------
output "node_pool_ids" {
  description = "Map of node pool name → node pool ID."
  value       = { for k, v in huaweicloud_cce_node_pool.this : k => v.id }
}
