# ------------------------------------------------------------------
# CCE / Add-ons module: inputs
# ------------------------------------------------------------------
variable "region" {
  type        = string
  description = "Huawei region. Used to look up the IAM project ID for the autoscaler's tenant_id."
}

variable "cluster_id" {
  type        = string
  description = "Cluster the addons are installed into."
}

variable "dew_provider_version" {
  type        = string
  description = "CCE Secrets Manager for DEW add-on version."
  default     = "1.1.123"
}

variable "metrics_server_version" {
  type        = string
  description = "Kubernetes Metrics Server add-on version compatible with the CCE cluster version."
  default     = "1.3.138"
}
