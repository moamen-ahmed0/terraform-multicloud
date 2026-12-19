# ------------------------------------------------------------------
# Network example: inputs
# ------------------------------------------------------------------

variable "profile" {
  type = string
}

variable "region" {
  type = string
}

variable "compartment_id" {
  type = string
}

variable "environment" {
  type = string
}

variable "vcn_cidrs" {
  type = list(string)
}

variable "vpn_file" {
  type    = string
  default = null # e.g. "vpn.yaml"
}

variable "peerings" {
  type = map(object({
    role                 = string
    peer_tenancy_id      = string
    peer_lpg_id          = optional(string, null)
    peer_cidrs           = optional(list(string), [])
    requestor_group_name = optional(string, null)
    requestor_group_id   = optional(string, null)
    create_policy        = optional(bool, true)
    route_table_keys     = optional(list(string), ["private"])
  }))
  default = {}
}
