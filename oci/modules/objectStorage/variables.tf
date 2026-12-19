# ------------------------------------------------------------------
# Object Storage module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name used in resource naming (e.g. staging, prod)"
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where all resources are created"
}

variable "region" {
  type        = string
  description = "OCI region (e.g. af-casablanca-1)"
}

variable "vault_management_endpoint" {
  type        = string
  description = "KMS vault management endpoint used to create the bucket encryption key."
}

variable "buckets_file" {
  type        = string
  description = "Path to a YAML file listing bucket names under the `buckets` key."
}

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
