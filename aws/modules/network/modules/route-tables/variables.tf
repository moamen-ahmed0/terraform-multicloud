# ------------------------------------------------------------------
# Network / Route Tables module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Label prefix for resources."
}

variable "scope" {
  type        = string
  description = "Scope tag value and name segment (legacy value: \"main-vpc\")."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID to attach the route tables to."
}

variable "route_tables" {
  type = map(object({
    routes = map(object({
      destination_cidr_block = string
      gateway_id             = optional(string)
      nat_gateway_id         = optional(string)
    }))
  }))
  description = "Map of route tables to create. Key is the route table name (e.g. \"public\"/\"private\"), used to build the Name tag \"<base_name>-<scope>-<key>-route-table\". Each route sets exactly one target (gateway_id / nat_gateway_id)."
  default     = {}
}

variable "subnet_ids" {
  type        = map(string)
  description = "Map of subnet key (\"<network>-<index>\") to subnet ID, used for route table associations."
  default     = {}
}

variable "associations" {
  type        = map(string)
  description = "Map of subnet key (\"<network>-<index>\") to the route table name it attaches to."
  default     = {}
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
