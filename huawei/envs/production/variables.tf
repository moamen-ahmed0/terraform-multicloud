# ------------------------------------------------------------------
# Production: inputs
# ------------------------------------------------------------------

variable "region" {
  type        = string
  description = "Region of this environment, e.g. \"af-north-1\"."
}

variable "environment" {
  type        = string
  description = "Environment name, used in resource names, e.g. \"staging\"."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for all resource names, e.g. \"acme\" gives \"acme-staging-...\"."
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block. Subnets are carved from it (config/subnets.yaml)."
}

variable "evs_kms_agency_id" {
  type        = string
  description = "ID of the EVSAccessKMS agency, from the envs/global output."
}
