# ------------------------------------------------------------------
# DNS module: inputs
# ------------------------------------------------------------------
variable "environment" {
  type        = string
  description = "Environment name used in tags"
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where DNS zones are created"
}

variable "zones_file" {
  type        = string
  description = "Path to a YAML file with a top-level `zones:` list describing the zones and their records."
}

variable "vcn_id" {
  type        = string
  default     = null
  description = "VCN OCID whose default resolver the private view is attached to — this is what makes `scope: PRIVATE` zones resolve inside the VCN. Required when the zones file declares any PRIVATE zone; leave null when every zone is GLOBAL."
}

variable "resolver_endpoint_subnet_id" {
  type        = string
  default     = null
  description = "Subnet OCID for a DNS listening endpoint, so clients outside the VCN (over a tunnel or VPN) can resolve the PRIVATE zones. Leave null when only in-VCN workloads need them."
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

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
