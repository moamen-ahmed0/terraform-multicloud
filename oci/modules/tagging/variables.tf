# ------------------------------------------------------------------
# Tagging module: inputs
# ------------------------------------------------------------------

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where the tag namespace is created. Typically the tenancy (root) compartment so tags are usable everywhere."
}

variable "tag_namespace" {
  type        = string
  default     = "governance"
  description = "Name of the governance tag namespace to create. Other modules use the same value as their tag_namespace."
}
