# ------------------------------------------------------------------
# Network / Subnets module: inputs
# ------------------------------------------------------------------
variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "environment" {
  type        = string
  description = "environment name."
}

variable "common_tags" {
  type        = map(string)
  description = "tags applied to subnets."
  default     = {}
}

variable "subnets" {
  type = map(object({
    cidr       = string
    gateway_ip = string
    is_private = bool
  }))
  description = "Map of subnets to create. Key is the subnet name."
  default     = {}
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR. Source for the intra-VPC ACL ingress rules."
}

variable "vpn_peer_cidrs" {
  type        = list(string)
  description = "Networks behind the site-to-site VPN. The private ACL allows the vpn_peer_protocols from them."
  default     = []
}

variable "vpn_peer_protocols" {
  type        = list(string)
  description = "Protocols the private ACL allows from the VPN peers (tcp, udp, icmp), all ports. Security groups still pick the ports."
  default     = ["tcp"]

  validation {
    condition     = length(var.vpn_peer_protocols) > 0 && alltrue([for p in var.vpn_peer_protocols : contains(["tcp", "udp", "icmp"], p)]) && length(distinct(var.vpn_peer_protocols)) == length(var.vpn_peer_protocols)
    error_message = "vpn_peer_protocols must be a non-empty list of distinct values from: tcp, udp, icmp."
  }
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
