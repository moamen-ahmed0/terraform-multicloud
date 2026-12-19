# ------------------------------------------------------------------
# Global: inputs
# ------------------------------------------------------------------

variable "profile" {
  type        = string
  description = "OCI CLI config profile (~/.oci/config)."
}

variable "home_region" {
  type        = string
  description = "Home region of the tenancy, e.g. \"eu-frankfurt-1\"."
}

variable "tenancy_id" {
  type        = string
  description = "Tenancy OCID. The tag namespace is created in the root compartment so it is usable everywhere."
}

variable "tag_namespace" {
  type        = string
  default     = "governance"
  description = "Name of the governance tag namespace. Every environment uses the same value."
}
