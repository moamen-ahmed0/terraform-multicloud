# ------------------------------------------------------------------
# Observability module: inputs
# ------------------------------------------------------------------

variable "region" {
  type        = string
  description = "OCI region (e.g. af-casablanca-1). Used in IAM policy statements and the S3-compat endpoint URL."
}

variable "environment" {
  type        = string
  description = "Environment label used in resource naming and IAM rules (e.g. staging, prod)."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where all observability resources live."
}

variable "user_email" {
  type        = string
  default     = "platform@example.com"
  description = "Email for the observability IAM service user."
}
# ==================================================================
# Tagging mode
# ==================================================================

variable "use_defined_tags" {
  type        = bool
  default     = false
  description = "When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way."
}

variable "tag_namespace" {
  type        = string
  default     = "governance"
  description = "Name of the governance tag namespace created by the tagging module. Used when use_defined_tags is true."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
