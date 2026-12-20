# ------------------------------------------------------------------
# CCE / CCE module: outputs
# ------------------------------------------------------------------
output "cluster_id" {
  description = "ID of the CCE cluster."
  value       = huaweicloud_cce_cluster.this.id
}

output "cluster_name" {
  description = "Name of the CCE cluster."
  value       = huaweicloud_cce_cluster.this.name
}

output "cluster_endpoint" {
  description = "Kube-apiserver access endpoint of the CCE cluster."
  value       = try(huaweicloud_cce_cluster.this.certificate_clusters[0].server, "")
}
output "kube_config_raw" {
  description = "Raw kubeconfig for the CCE cluster."
  value       = huaweicloud_cce_cluster.this.kube_config_raw
  sensitive   = true
}

output "cluster_public_endpoint" {
  description = "Cluster public endpoint"
  value       = try(huaweicloud_vpc_eip.apiserver[0].publicip, null)
}
