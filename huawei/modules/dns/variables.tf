# ------------------------------------------------------------------
# DNS module: inputs
# ------------------------------------------------------------------

variable "environment" {
  description = "Environment name used in resource names and tags."
  type        = string
}

variable "region" {
  description = "Huawei Cloud region for DNS and VPC resources."
  type        = string
}

variable "vpc_id" {
  description = "Huawei VPC ID to associate with every PRIVATE DNS zone. Required if zones_file declares a PRIVATE zone."
  type        = string
  default     = null
}

variable "zones_file" {
  description = "Path to a YAML file containing a top-level zones list."
  type        = string
}

variable "endpoints_subnet_name" {
  type        = string
  default     = "dns-endpoints-subnet"
  description = "Name of the subnet the inbound DNS endpoint is deployed to (needed for private zones)."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
