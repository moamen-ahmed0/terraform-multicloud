# ------------------------------------------------------------------
# Production: inputs
# ------------------------------------------------------------------

variable "region" {
  type        = string
  description = "AWS region of this environment, e.g. \"eu-central-1\"."
}

variable "environment" {
  type        = string
  description = "Environment name, used in resource names, e.g. \"production\"."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for all resource names, e.g. \"acme\" gives \"acme-production-...\"."
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block. Subnets are carved from it (config/subnets.yaml)."
}

variable "eks_endpoint_public_access" {
  type        = bool
  default     = false
  description = "Make the EKS API endpoint reachable from the internet."
}
