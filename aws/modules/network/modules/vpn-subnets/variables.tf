# ------------------------------------------------------------------
# Network / VPN Subnets module: inputs
# ------------------------------------------------------------------

variable "vpc_id" {
  type        = string
  description = "VPC ID to attach the VPN subnets to."
}

variable "environment" {
  type        = string
  description = "Label prefix for resources."
}

variable "subnets" {
  type = map(object({
    cidr_block  = string
    remote_cidr = string
  }))
  description = "VPN subnets, keyed by VPN peer name (the key is used in resource names and state addresses). `cidr_block` is the subnet CIDR, `remote_cidr` the peer network routed via the VPN gateway."
}

variable "vpn_gateway_id" {
  type        = string
  description = "VPN gateway ID used for partner remote CIDR routes."
}

variable "nat_gw_id" {
  type        = string
  description = "NAT gateway ID used for the default route."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
