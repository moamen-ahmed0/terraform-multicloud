# ------------------------------------------------------------------
# Database module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name (e.g., staging, prod, dev)."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where DB systems are created."
}

variable "vault_id" {
  type        = string
  description = "OCI Vault OCID used to store database credentials."
}

variable "vault_management_endpoint" {
  type        = string
  description = "KMS vault management endpoint used to create per-database encryption keys."
}

variable "region" {
  type        = string
  description = "OCI region — used in MySQL IAM policy statements for object storage."
}

variable "vcn_id" {
  type        = string
  description = "VCN OCID — passed to submodules to create per-database NSGs."
}

variable "vcn_cidr" {
  type        = string
  description = "Primary CIDR block of the VCN — used to scope DB NSG ingress rules."
}

variable "subnet_ids" {
  type        = map(string)
  description = "Map of subnet IDs keyed by subnet name."
}

variable "database_config_file" {
  type        = string
  description = "Path to a YAML file with top-level 'mysql:' and/or 'postgresql:' keys."
}

variable "use_defined_tags" {
  type        = bool
  default     = false
  description = "When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace. When false, no governance tags are applied. Passed through to the mysql and postgresql submodules."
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
