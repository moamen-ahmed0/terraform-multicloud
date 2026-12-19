# ------------------------------------------------------------------
# Production: inputs
# ------------------------------------------------------------------

variable "profile" {
  type        = string
  description = "OCI CLI config profile (~/.oci/config)."
}

variable "region" {
  type        = string
  description = "Region of this environment, e.g. \"eu-frankfurt-1\"."
}

variable "home_region" {
  type        = string
  description = "Home region of the tenancy (IAM resources are created there)."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID for this environment."
}

variable "environment" {
  type        = string
  description = "Environment name, used in resource names, e.g. \"staging\"."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for all resource names, e.g. \"acme\" gives \"acme-staging-...\"."
}

variable "use_defined_tags" {
  type        = bool
  default     = true
  description = "Apply governance tags as OCI defined tags. Needs the tag namespace from envs/global."
}

variable "tag_namespace" {
  type        = string
  default     = "governance"
  description = "Governance tag namespace created by envs/global."
}

variable "vcn_cidrs" {
  type        = list(string)
  description = "VCN CIDR blocks. Subnets are carved from the first one (config/subnets.yaml)."
}

variable "kubernetes_version" {
  type        = string
  description = "OKE Kubernetes version, e.g. \"v1.36.1\"."
}

variable "addon_versions" {
  type        = map(string)
  default     = {}
  description = "OKE add-on versions. Unset add-ons keep the module defaults."
}

variable "boot_volume_size_gb" {
  type        = number
  default     = 50
  description = "Default boot volume size (GB) for OKE worker nodes."
}

variable "node_pool_scaler_image" {
  type        = string
  default     = null
  description = "OCIR image of the node pool scaler. When set, worker nodes sleep outside working hours."
}
