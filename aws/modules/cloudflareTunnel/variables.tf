# ------------------------------------------------------------------
# Cloudflare Tunnel module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name, e.g. staging or production."

  validation {
    condition     = length(trimspace(var.environment)) > 0
    error_message = "environment must not be empty."
  }
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC returned by the network module."
}

variable "subnet_id" {
  type        = string
  description = "ID of the private subnet for the connector (needs outbound internet through NAT)."
}

variable "instance_type" {
  type        = string
  default     = "t3.small"
  description = "EC2 instance type of the connector (x86_64)."
}

variable "ami_id" {
  type        = string
  default     = null
  description = "AMI for the connector. Default: the latest Amazon Linux 2023 (x86_64), read once at create time."
}

variable "root_volume_size" {
  type        = number
  default     = 20
  description = "Root volume size in GiB."
}

variable "secret_recovery_window_days" {
  type        = number
  default     = 7
  description = "Days before a deleted token secret is gone for good. 0 deletes it at once (test setups)."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
