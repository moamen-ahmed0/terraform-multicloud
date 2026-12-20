# ------------------------------------------------------------------
# Database module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name (e.g., staging, prod, dev)"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where databases will be created"
}

variable "subnet_ids" {
  type        = map(list(string))
  description = "Subnet ID lists keyed by network name. Pass the subnet_ids output of the network module."
}

variable "rds_config_file" {
  type        = string
  description = "Path to a YAML file containing the RDS instances map."
}

variable "allowed_cidr_blocks" {
  type        = list(string)
  description = "Source CIDRs allowed to reach the DB port. Unused by a database that adopts its security group."
}

variable "secret_recovery_window_in_days" {
  type        = number
  default     = 30
  description = "Secrets Manager recovery window. 0 frees secret names immediately for a destroy/re-apply; 30 for prod."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
