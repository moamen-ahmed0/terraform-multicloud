# ------------------------------------------------------------------
# Network / Peering module: inputs
# ------------------------------------------------------------------

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where the local peering gateways are created. Without tenancy_id the requestor group and peering policies are created here too, so it must then be the tenancy OCID: OCI only accepts Define/Endorse/Admit statements in the root compartment."
}

variable "tenancy_id" {
  type        = string
  default     = null
  description = "Tenancy OCID. When set, the requestor group and peering policies are created in the tenancy root while compartment_id can be a child compartment. When null, they are created in compartment_id."
}

variable "vcn_id" {
  type        = string
  description = "VCN OCID the local peering gateways attach to."
}

variable "environment" {
  type        = string
  description = "Label prefix for resources."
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

    # requestor only: create requestor_group_name here rather than referencing an
    # existing group. Use a dedicated group — endorsing Administrators hands the
    # peer tenancy a path through this tenancy's admins.
    create_requestor_group   = optional(bool, false)
    requestor_group_user_ids = optional(list(string), []) # members of that group; whoever runs the connect must be in it

    create_policy = optional(bool, true)
  }))
  description = "Cross-tenancy local peerings, keyed by peer name. Peer CIDRs must not overlap this VCN's CIDR."
  default     = {}

  validation {
    condition     = alltrue([for p in var.peerings : contains(["requestor", "acceptor"], p.role)])
    error_message = "role must be either \"requestor\" or \"acceptor\"."
  }

  validation {
    condition     = alltrue([for p in var.peerings : p.role != "requestor" || !p.create_policy || p.requestor_group_name != null])
    error_message = "A requestor peering with create_policy needs requestor_group_name (the local group that initiates the peering)."
  }

  validation {
    condition     = alltrue([for p in var.peerings : p.role != "acceptor" || !p.create_policy || p.requestor_group_id != null])
    error_message = "An acceptor peering with create_policy needs requestor_group_id (the group OCID in the requestor tenancy)."
  }

  validation {
    condition     = alltrue([for p in var.peerings : !p.create_requestor_group || p.requestor_group_name != null])
    error_message = "create_requestor_group needs requestor_group_name (the group to create)."
  }

  validation {
    condition     = alltrue([for p in var.peerings : !p.create_requestor_group || p.role == "requestor"])
    error_message = "create_requestor_group is only valid on a requestor peering."
  }

  validation {
    condition     = alltrue([for p in var.peerings : alltrue([for c in p.peer_cidrs : can(cidrhost(c, 0))])])
    error_message = "peer_cidrs must contain valid IPv4 CIDR blocks."
  }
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
