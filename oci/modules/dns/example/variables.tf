# ------------------------------------------------------------------
# DNS example: inputs
# ------------------------------------------------------------------

variable "profile" {
  type        = string
  description = "OCI CLI profile name"
}

variable "region" {
  type        = string
  description = "OCI region"
}

variable "environment" {
  type        = string
  description = "Environment name"
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where DNS zones are created"
}
