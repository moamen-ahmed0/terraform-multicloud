# ------------------------------------------------------------------
# Network / NAT module: inputs
# ------------------------------------------------------------------
variable "name" {
  description = "Name applied to the NAT gateway, shared bandwidth, and EIP."
  type        = string
}

variable "spec" {
  description = "NAT gateway size: \"1\" (small), \"2\" (medium), \"3\" (large), \"4\" (extra-large)."
  type        = string
  default     = "1"

  validation {
    condition     = contains(["1", "2", "3", "4"], var.spec)
    error_message = "spec must be one of \"1\", \"2\", \"3\", \"4\"."
  }
}

variable "vpc_id" {
  description = "ID of the VPC the NAT gateway lives in."
  type        = string
}

variable "subnet_ids" {
  description = "Map of subnet names to subnet IDs."
  type        = map(string)
}

variable "snat_subnet_ids" {
  description = "Map of subnets (key => subnet_id) to configure outbound SNAT rules for."
  type        = map(string)
  default     = {}
}

variable "environment" {
  description = "Name of the environment (e.g., prod, dev, test). Used to construct resource names and tags."
  type        = string
}

variable "common_tags" {
  type        = map(string)
  description = "common tags for all nat resources."
  default     = {}
}

variable "subnet_name" {
  type        = string
  default     = "nat-subnet"
  description = "Subnet (a key of subnet_ids) the NAT gateway is placed in."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
