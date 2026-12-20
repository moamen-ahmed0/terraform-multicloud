# ------------------------------------------------------------------
# Network / VPC module: inputs
# ------------------------------------------------------------------
variable "vpc_cidr" {
  description = "CIDR block for the VPC, e.g. 192.168.0.0/16."
  type        = string
}

variable "environment" {
  type        = string
  description = "environment name"

}

variable "common_tags" {
  type        = map(string)
  description = "tags applied to every vpc. Each merges in its own Name tag."
  default     = {}
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
