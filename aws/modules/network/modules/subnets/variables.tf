# ------------------------------------------------------------------
# Network / Subnets module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Label prefix for resources."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID to attach the subnets to."
}



variable "subnets" {
  type = map(object({
    cidr_block = string
    network    = string
    index      = number
    is_public  = bool
    extra_tags = optional(map(string), {})
  }))
  description = "Map of subnets to create. Key is \"<network>-<index>\"; index is the availability zone slot."
  default     = {}
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
