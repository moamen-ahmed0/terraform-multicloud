# ------------------------------------------------------------------
# Cloudflare Tunnel example: inputs
# ------------------------------------------------------------------

variable "profile" {
  type        = string
  description = "OCI CLI config profile name."
}

variable "region" {
  type        = string
  description = "OCI region (e.g. af-casablanca-1)."
}

variable "environment" {
  type        = string
  description = "Environment name: dev | staging | prod."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID."
}

variable "vcn_cidrs" {
  type        = list(string)
  description = "VCN CIDR blocks for the network module."
}
