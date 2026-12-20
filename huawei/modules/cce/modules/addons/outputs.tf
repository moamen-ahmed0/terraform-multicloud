# ------------------------------------------------------------------
# CCE / Add-ons module: outputs
# ------------------------------------------------------------------
output "autoscaler_id" {
  description = "ID of the autoscaler addon."
  value       = huaweicloud_cce_addon.autoscaler.id
}

output "dew_provider_id" {
  description = "ID of the CCE Secrets Manager for DEW addon."
  value       = huaweicloud_cce_addon.dew_provider.id
}

output "metrics_server_id" {
  description = "ID of the Kubernetes Metrics Server addon."
  value       = huaweicloud_cce_addon.metrics_server.id
}
