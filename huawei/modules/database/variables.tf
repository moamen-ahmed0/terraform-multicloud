# ------------------------------------------------------------------
# Database module: inputs
# ------------------------------------------------------------------
variable "region" {
  type        = string
  description = "Huawei Cloud region used to scope the RDS autoscaling agency policy."
}

variable "environment" {
  type        = string
  description = "Environment name."
}

variable "vpc_id" {
  type        = string
  description = "Target VPC ID."
}

variable "subnet_ids" {
  type        = map(string)
  description = "Map of subnet names to IDs."
}

variable "rds_config_file" {
  type        = string
  description = "Path to rds.yaml configuration file."
}

variable "allowed_cidr_blocks" {
  type        = list(string)
  description = "Allowed ingress CIDRs."
  default     = []
}

variable "manage_autoscaling_agency" {
  type        = bool
  description = "Whether this stack creates the account-level RDS storage autoscaling agency when needed."
  default     = true
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
