# ------------------------------------------------------------------
# Database example: inputs
# ------------------------------------------------------------------

variable "profile" {
  type        = string
  description = "OCI CLI profile name to use for authentication."
}

variable "region" {
  type        = string
  description = "OCI region (e.g. af-casablanca-1)."
}

variable "environment" {
  type        = string
  description = "Environment name (e.g. poc, staging, prod)."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where resources are created."
}

variable "vcn_cidrs" {
  type        = list(string)
  description = "CIDR blocks for the VCN."
}
