# ------------------------------------------------------------------
# Vault module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name used in naming and tags"
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where Vault, Keys, and policies are created"
}

variable "workload_keys" {
  type        = set(string)
  description = "Set of key display name suffixes. Each entry becomes a key named \"<environment>-<name>\" (e.g. [\"oke-cluster-key\", \"oke-workers-key\"])."
  default     = []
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
