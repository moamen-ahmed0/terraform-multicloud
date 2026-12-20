# ------------------------------------------------------------------
# CCE example: outputs
# ------------------------------------------------------------------
output "cluster_id" {
  description = "The ID of the created CCE cluster."
  value       = module.cce_cluster.cluster_id
}

output "cluster_name" {
  description = "The name of the created CCE cluster."
  value       = module.cce_cluster.cluster_name
}

output "cluster_endpoint" {
  description = "The endpoint of the CCE cluster."
  value       = module.cce_cluster.cluster_endpoint
}

output "node_pool_ids" {
  description = "Map of created CCE node pool IDs."
  value       = module.cce_cluster.node_pool_ids
}

output "kube_config_raw" {
  description = "kubeconfig for the cluster. Contains admin credentials."
  value       = module.cce_cluster.kube_config_raw
  sensitive   = true
}

output "connect" {
  description = "connect"
  value       = <<-EOT
    terraform output -raw kube_config_raw > /tmp/cce.config
    kubectl --kubeconfig=/tmp/cce.config config rename-context externalTLSVerify dev-cce
    kubectl --kubeconfig=/tmp/cce.config config delete-context external 2>/dev/null
    kubectl --kubeconfig=/tmp/cce.config config delete-context internal 2>/dev/null
    kubectl --kubeconfig=/tmp/cce.config config delete-cluster externalCluster 2>/dev/null
    kubectl --kubeconfig=/tmp/cce.config config delete-cluster internalCluster 2>/dev/null
    kubectl config delete-context dev-cce 2>/dev/null
    kubectl config delete-cluster externalClusterTLSVerify 2>/dev/null
    kubectl config delete-user user 2>/dev/null
    KUBECONFIG=~/.kube/config:/tmp/cce.config kubectl config view --flatten > /tmp/merged.config && mv /tmp/merged.config ~/.kube/config
    kubectl config use-context dev-cce
  EOT
}

output "bucket_ids" {
  description = "Map of logical bucket name -> bucket ID"
  value       = module.obs.bucket_ids
}

output "bucket_names" {
  description = "Map of logical bucket name -> actual bucket name"
  value       = module.obs.bucket_names
}

output "bucket_domain_names" {
  description = "Map of logical bucket name -> bucket domain name"
  value       = module.obs.bucket_domain_names
}

output "bucket_regions" {
  description = "Map of logical bucket name -> region"
  value       = module.obs.bucket_regions
}

output "bucket_endpoint" {
  description = "Map of logical bucket name -> bucket endpoint"
  value       = module.obs.bucket_endpoint
}

output "database_instances" {
  description = "Details of created RDS database instances (id, name, private_ip, status, port)."
  value       = module.database.instances
}

output "database_private_ips" {
  description = "Map of instance key -> private IP address of each RDS instance."
  value       = module.database.private_ips
}
