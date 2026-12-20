# ------------------------------------------------------------------
# CCE module: outputs
# ------------------------------------------------------------------
output "cluster_id" {
  description = "The ID of the created CCE cluster."
  value       = module.cce.cluster_id
}

output "cluster_name" {
  description = "The name of the created CCE cluster."
  value       = module.cce.cluster_name
}

output "cluster_endpoint" {
  description = "The kube-apiserver endpoint of the CCE cluster."
  value       = module.cce.cluster_endpoint
}

output "node_pool_ids" {
  description = "Map of node pool name → node pool ID."
  value       = module.node_pool.node_pool_ids
}

output "metrics_server_addon_id" {
  description = "ID of the Kubernetes Metrics Server addon."
  value       = module.addons.metrics_server_id
}

output "keypair_name" {
  description = "Name of the SSH key pair shared by all node pools."
  value       = huaweicloud_compute_keypair.cce.name
}

output "kube_config_raw" {
  description = "kubeconfig for the cluster. Contains admin credentials - write it to a file rather than printing it."
  value       = module.cce.kube_config_raw
  sensitive   = true
}

output "pod_identity_association_ids" {
  description = "Map of pod identity name → pod identity association ID."
  value       = { for name, association in huaweicloud_cce_cluster_pod_identity_association.this : name => association.id }
}

output "pod_identity_agency_names" {
  description = "Map of pod identity name → the agency the module made for it."
  value       = { for name, agency in huaweicloud_identity_agency.pod_identity : name => agency.name }
}
