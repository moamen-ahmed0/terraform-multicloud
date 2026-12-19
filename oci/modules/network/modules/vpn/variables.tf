# ------------------------------------------------------------------
# Network / VPN module: inputs
# ------------------------------------------------------------------

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where the VPN resources are created."
}

variable "vcn_id" {
  type        = string
  description = "VCN OCID to attach the DRG to."
}

variable "environment" {
  type        = string
  description = "Label prefix for resources."
}

variable "connections" {
  type = map(object({
    # ---- From the integration ----
    cpe_ip_address       = string                     # their public VPN endpoint
    cpe_local_identifier = optional(string)           # their IKE identifier, when the device is behind NAT; default: cpe_ip_address
    static_routes        = optional(list(string), []) # their CIDRs; unused under POLICY but OCI still requires at least one

    # ---- Optional ----
    tunnel_names = optional(list(string), ["tunnel-1", "tunnel-2"])

    # ---- Crypto: must match the integration's phase 1 / phase 2 sheet ----
    ike_version = optional(string, "V2")     # V1 | V2
    routing     = optional(string, "STATIC") # STATIC | POLICY

    phase_one = optional(object({
      encryption_algorithm     = string           # AES_128_CBC | AES_192_CBC | AES_256_CBC
      authentication_algorithm = string           # SHA1_96 | SHA2_256 | SHA2_384
      dh_group                 = string           # GROUP2 | GROUP5 | GROUP14 | GROUP19 | GROUP20 | GROUP24
      lifetime                 = optional(number) # seconds; default 28800, max 36000
    }), null)

    phase_two = optional(object({
      encryption_algorithm     = string                 # AES_*_CBC | AES_*_GCM
      authentication_algorithm = optional(string, null) # HMAC_SHA1_128 | HMAC_SHA2_256_128 | HMAC_SHA2_384_192; null with GCM
      dh_group                 = optional(string, null) # required when pfs_enabled
      pfs_enabled              = optional(bool, true)
      lifetime                 = optional(number) # seconds; default 3600, max 14400
    }), null)

    # Traffic selectors, required when routing = "POLICY"
    encryption_domain = optional(object({
      oracle_traffic_selector = list(string) # ours
      cpe_traffic_selector    = list(string) # theirs
    }), null)
  }))
  description = "Site-to-site IPSec connections, keyed by peer name (e.g. \"partner\"). Peer CIDRs must not overlap the VCN CIDR."
  default     = {}

  validation {
    condition = alltrue([
      for c in var.connections : c.routing != "STATIC" || length(c.static_routes) > 0
    ])
    error_message = "A connection using STATIC routing needs at least one static route (the integration's CIDR)."
  }

  validation {
    condition     = alltrue([for c in var.connections : can(cidrhost("${c.cpe_ip_address}/32", 0))])
    error_message = "cpe_ip_address must be a valid IPv4 address."
  }


  validation {
    condition     = alltrue([for c in var.connections : coalesce(try(c.phase_one.lifetime, 0), 0) <= 36000])
    error_message = "phase_one.lifetime must be 36000 seconds or less (OCI limit)."
  }

  validation {
    condition     = alltrue([for c in var.connections : coalesce(try(c.phase_two.lifetime, 0), 0) <= 14400])
    error_message = "phase_two.lifetime must be 14400 seconds or less (OCI limit)."
  }
}


variable "defined_tags" {
  type        = map(string)
  description = "Defined tags applied to this module's resources (namespace.key => value). Empty by default."
  default     = {}
}

variable "dhcp_options_id" {
  type        = string
  description = "DHCP options OCID for the VPN subnets."
  default     = null
}

variable "security_list_id" {
  type        = string
  description = "Security list OCID for the VPN subnets."
  default     = null
}

variable "route_tables" {
  type = map(object({
    connections = list(string) # DRG route to each connection's static_routes
    gateway_rules = list(object({
      description       = optional(string)
      destination       = string
      destination_type  = string
      network_entity_id = string
    }))
    peering_rules = list(object({
      description       = optional(string)
      destination       = string
      destination_type  = string
      network_entity_id = string
    }))
  }))
  description = "VPN route tables, keyed by name."
  default     = {}
}

variable "subnets" {
  type = map(object({
    cidr_block  = string
    dns_label   = string
    route_table = string
  }))
  description = "VPN subnets (private), keyed by name."
  default     = {}
}

variable "proxies" {
  type = map(object({
    subnet     = string           # a VPN subnet name
    private_ip = optional(string) # fixed IP; default: OCI picks
    forwards = list(object({
      listen = number # port nginx listens on
      target = string # host:port through the tunnel
    }))
  }))
  description = "nginx TCP proxies in the VPN subnets, keyed by name."
  default     = {}
}

variable "vault_id" {
  type        = string
  description = "Vault OCID for the proxies' SSH private key secrets."
  default     = null
}

variable "vault_management_endpoint" {
  type        = string
  description = "Vault management endpoint; the module creates its own KMS key there for the proxies' secrets."
  default     = null
}

variable "proxy_allowed_cidrs" {
  type        = list(string)
  description = "Client CIDRs allowed through the proxies (nginx allow list)."
  default     = []
}

variable "proxy_nginx_version" {
  type        = string
  description = "nginx version installed on the proxies from the nginx.org stable repo, then version-locked. Only applies at instance creation."
  default     = "1.30.7"

  validation {
    condition     = can(regex("^1\\.[0-9]+\\.[0-9]+$", var.proxy_nginx_version))
    error_message = "proxy_nginx_version must be a plain nginx version such as 1.30.7."
  }
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
