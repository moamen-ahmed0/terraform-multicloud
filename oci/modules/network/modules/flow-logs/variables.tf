# ------------------------------------------------------------------
# Network / Flow Logs module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Label prefix for resources."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where flow log resources are created."
}

variable "vcn_id" {
  type        = string
  description = "VCN OCID for which flow logs are enabled."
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
