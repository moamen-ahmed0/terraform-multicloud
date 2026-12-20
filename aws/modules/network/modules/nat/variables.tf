# ------------------------------------------------------------------
# Network / NAT module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Label prefix for resources."
}

variable "scope" {
  type        = string
  description = "Scope tag value (legacy value: \"main-vpc\")."
}

variable "public_subnet_id" {
  type        = string
  description = "Public subnet ID the NAT gateway is placed in."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
