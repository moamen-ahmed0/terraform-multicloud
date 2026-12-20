# ------------------------------------------------------------------
# Production: outputs
# ------------------------------------------------------------------

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.network.vpc_id
}

output "eks_cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "configure_kubectl" {
  description = "Command that adds the cluster to your kubeconfig."
  value       = module.eks.configure_kubectl
}

output "database_endpoints" {
  description = "RDS endpoints, by database."
  value       = module.database.database_endpoints
}

output "bucket_arns" {
  description = "S3 bucket ARNs, by bucket name."
  value       = module.s3.bucket_arns
}

output "events_topic_arn" {
  description = "ARN of the events SNS topic."
  value       = module.events.sns_topic_arn
}

output "cloudflare_token_secret_name" {
  description = "Secrets Manager secret to put the Cloudflare Tunnel token in."
  value       = module.cloudflare_tunnel.token_secret_name
}

output "cloudflare_instance_id" {
  description = "Connector instance ID (aws ssm start-session --target <id>)."
  value       = module.cloudflare_tunnel.instance_id
}
