# ------------------------------------------------------------------
# Network / Subnets module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Label prefix for resources."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where the subnets are created."
}

variable "vcn_id" {
  type        = string
  description = "VCN OCID to attach the subnets to."
}

variable "dhcp_options_id" {
  type        = string
  description = "DHCP options OCID attached to the subnets."
}


variable "vcn_cidrs" {
  type        = list(string)
  description = "VCN CIDR blocks. Used as ingress sources on the intra-VCN TCP security list created and attached to every subnet."
}

variable "subnets" {
  type = map(object({
    cidr_block     = string
    dns_label      = string
    is_private     = bool
    route_table_id = string
  }))
  description = "Map of subnets to create. Key is the subnet name, used as the subnet display_name."
  default     = {}
}
variable "defined_tags" {
  type        = map(string)
  description = "Defined tags applied to this module's resources (namespace.key => value). Empty by default."
  default     = {}
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
