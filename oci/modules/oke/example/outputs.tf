# ------------------------------------------------------------------
# OKE example: outputs
# ------------------------------------------------------------------

output "vcn_id" {
  description = "VCN ID created by network module"
  value       = module.network.vcn_id
}

output "subnet_ids" {
  description = "Subnet IDs map created by network module"
  value       = module.network.subnet_ids
}

output "oke_cluster_id" {
  description = "OKE cluster OCID"
  value       = module.oke.cluster_id
}

output "oke_node_pool_scaler" {
  description = "Scheduled worker scaling: function and schedule OCIDs (empty unless node_pool_scaler_image is set)"
  value       = module.oke.node_pool_scaler
}

output "oke_worker_pool_ids" {
  description = "Map of scope name to node pool OCID — use these in Cluster Autoscaler --nodes= args"
  value       = module.oke.worker_pool_ids
}
