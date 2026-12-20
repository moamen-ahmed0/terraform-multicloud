# ------------------------------------------------------------------
# Network / Flow Logs module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Label prefix for resources."
}

variable "scope" {
  type        = string
  description = "Scope tag value and name segment (legacy value: \"main-vpc\")."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID for which flow logs are enabled."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
