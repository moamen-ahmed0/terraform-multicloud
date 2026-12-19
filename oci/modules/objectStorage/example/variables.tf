# ------------------------------------------------------------------
# Object Storage example: inputs
# ------------------------------------------------------------------

variable "profile" {
  type        = string
  description = "Profile used for OCI provider"
}

variable "region" {
  type        = string
  description = "OCI region (e.g. af-casablanca-1)"
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where resources are created"
}

variable "environment" {
  type        = string
  description = "Environment name used in resource naming (e.g. staging, prod)"
}
