# ------------------------------------------------------------------
# Network / VCN module: inputs
# ------------------------------------------------------------------

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where the VCN is created."
}

variable "vcn_cidrs" {
  type        = list(string)
  description = "IPv4 CIDR blocks for the VCN."
}

variable "environment" {
  type        = string
  description = "Label prefix for resources."
}

variable "defined_tags" {
  type        = map(string)
  description = "Defined tags applied to this module's resources (namespace.key => value). Empty by default."
  default     = {}
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
