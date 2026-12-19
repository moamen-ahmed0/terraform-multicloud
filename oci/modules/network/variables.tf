# ------------------------------------------------------------------
# Network module: inputs
# ------------------------------------------------------------------

variable "compartment_id" {
  type        = string
  description = "compartment id where to create all resources"
}

variable "tenancy_id" {
  type        = string
  default     = null
  description = "Tenancy OCID. When set, the peering IAM resources (requestor group and peering policies) are created in the tenancy root while compartment_id can be a child compartment. When null, they are created in compartment_id, which must then be the tenancy OCID."
}

variable "environment" {
  type        = string
  description = "Environment name used in resource naming (e.g. poc, staging, prod)"
}

variable "vcn_cidrs" {
  type        = list(string)
  description = "The list of IPv4 CIDR blocks the VCN will use."
}

variable "subnets_file" {
  type        = string
  description = "Path to the subnets YAML: `subnets`, `associations` (route table -> subnets) and optional `extra_route_tables` (name -> { nat_gateway = true, service_gateway = false })."
}

variable "use_defined_tags" {
  type        = bool
  default     = false
  description = "When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way."
}



variable "peerings" {
  type = map(object({
    # requestor establishes the connection; acceptor only exposes its LPG and admits the peer.
    role            = string
    peer_tenancy_id = string

    peer_lpg_id = optional(string, null)     # requestor only, after the acceptor shares its LPG OCID
    peer_cidrs  = optional(list(string), []) # peer VCN CIDRs, routed to this LPG

    requestor_group_name = optional(string, null) # requestor only: local group that gets the Endorse
    requestor_group_id   = optional(string, null) # acceptor only: that group's OCID in the peer tenancy

    create_requestor_group   = optional(bool, false)      # requestor only: create the group here instead of referencing one
    requestor_group_user_ids = optional(list(string), []) # members of that group; whoever runs the connect must be in it

    create_policy    = optional(bool, true)
    route_table_keys = optional(list(string), ["private"]) # route tables that get the peer routes
  }))
  description = "Same-region cross-tenancy VCN peerings, keyed by peer name. Both tenancies use this module: one side sets role = \"requestor\", the other role = \"acceptor\". Peer CIDRs must not overlap this VCN's CIDR."
  default     = {}

}

variable "vpn_file" {
  type        = string
  description = "Path to the VPN YAML: `subnets`, `route_tables` (name -> { nat_gateway, service_gateway, connections, subnets }) and `connections` (IPSec). Null = no VPN."
  default     = null
}

variable "vault_id" {
  type        = string
  description = "Vault OCID for the VPN proxies' SSH key secrets. Needed when the vpn file has `proxies`."
  default     = null
}

variable "vault_management_endpoint" {
  type        = string
  description = "Vault management endpoint; the VPN module creates its own KMS key there for the proxies' secrets."
  default     = null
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
