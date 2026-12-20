# ------------------------------------------------------------------
# EKS module: outputs
# ------------------------------------------------------------------

data "aws_region" "current" {}

output "configure_kubectl" {
  description = "Command to update kubeconfig and connect kubectl to the cluster."
  value       = "aws eks update-kubeconfig --region ${data.aws_region.current.region} --name ${module.eks.cluster_name}"
}

output "cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "cluster_arn" {
  description = "EKS cluster ARN."
  value       = module.eks.cluster_arn
}

output "cluster_endpoint" {
  description = "Endpoint for the EKS Kubernetes API server."
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data for the cluster (for kubeconfig)."
  value       = module.eks.cluster_certificate_authority_data
}

output "cluster_security_group_id" {
  description = "Cluster security group ID created by EKS (control-plane to node communication)."
  value       = module.eks.cluster_security_group_id
}

output "node_security_group_id" {
  description = "Node shared security group ID."
  value       = module.eks.node_security_group_id
}

output "cluster_autoscaler_role_arn" {
  description = "IAM role for the cluster-autoscaler service account (kube-system/cluster-autoscaler)."
  value       = module.cluster_autoscaler_irsa_role.arn
}
