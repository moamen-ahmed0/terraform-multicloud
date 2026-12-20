# ------------------------------------------------------------------
# Network / VPN module: inputs
# ------------------------------------------------------------------
variable "environment" {
  description = "Label prefix for resources."
  type        = string
}

variable "name" {
  description = "Unique name for this VPN gateway within the environment. It is included in all resource names."
  type        = string

  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "name must not be empty."
  }
}

variable "common_tags" {
  description = "Tags applied to this module's resources."
  type        = map(string)
  default     = {}
}

variable "vpc_id" {
  description = "VPC ID to attach the VPN gateway to."
  type        = string
}

variable "connect_subnet_id" {
  description = "Subnet the VPN gateway uses for its own interface. Can be null while there are no connections."
  type        = string
  default     = null

  validation {
    condition     = var.connect_subnet_id != null || length(var.connections) == 0
    error_message = "connect_subnet_id is required once connections are defined."
  }
}

variable "local_subnets" {
  description = "Our CIDRs advertised to the peers. Must not overlap the peer subnets."
  type        = list(string)
}

variable "tunnel_prefix_length" {
  description = "Prefix length added to tunnel addresses given without one."
  type        = number
  default     = 30
}

variable "connections" {
  type = map(object({
    # ---- From the integration ----
    peer_gateway_ip        = string                 # their public VPN endpoint
    backup_peer_gateway_ip = optional(string, null) # their standby endpoint; fans out into a second connection on our standby EIP

    # ---- Existing customer gateways ----
    # Huawei allows one customer gateway per peer IP in an account. If one
    # already exists for the IP (e.g. another VPN to the same firewall), give
    # its ID: it is used as is, never created or deleted here.
    customer_gateway_id        = optional(string, null) # for peer_gateway_ip; null = create one
    backup_customer_gateway_id = optional(string, null) # for backup_peer_gateway_ip; null = create one

    # ---- Optional ----
    peer_subnets    = optional(list(string), []) # their CIDRs; required under static, optional under policy (policy_rules covers it instead)
    vpn_type        = optional(string, "static") # static | policy
    peer_id_type    = optional(string, "ip")     # ip | fqdn
    use_standby_eip = optional(bool, false)      # dial from our standby EIP instead of the master
    ha_role         = optional(string, null)     # master | slave
    enable_nqa      = optional(bool, null)       # link-quality probing

    # ---- Static routing ----
    tunnel_local_address = optional(string, null) # our tunnel interface address
    tunnel_peer_address  = optional(string, null) # their tunnel interface address

    # ---- Policy routing: selectors, required when vpn_type = "policy" ----
    # Omit entirely to get one rule for free: local_subnets[0] <-> peer_subnets.
    policy_rules = optional(list(object({
      rule_index  = optional(number, null) # defaults to position in the list, starting at 1
      source      = string                 # ours
      destination = list(string)           # theirs
    })), [])

    # ---- Crypto: must match the integration's phase 1 / phase 2 sheet ----
    # Omit either to keep Huawei's default proposal.
    ikepolicy = optional(object({
      ike_version              = optional(string, "v2")
      authentication_algorithm = optional(string, "sha2-256")
      encryption_algorithm     = optional(string, "aes-256")
      dh_group                 = optional(string, "group14")
      lifetime_seconds         = optional(number, 28800)
      authentication_method    = optional(string, "pre-share") # pre-share | digital-envelope-v2
      local_id_type            = optional(string, null)
      local_id                 = optional(string, null)
      peer_id_type             = optional(string, null)
      peer_id                  = optional(string, null)
      phase1_negotiation_mode  = optional(string, null) # v1 only
    }), null)

    ipsecpolicy = optional(object({
      authentication_algorithm = optional(string, "sha2-256")
      encryption_algorithm     = optional(string, "aes-256")
      pfs                      = optional(string, "group14")
      lifetime_seconds         = optional(number, 3600)
      encapsulation_mode       = optional(string, "tunnel")
      transform_protocol       = optional(string, "esp")
    }), null)
  }))
  description = "Site-to-site IPsec connections keyed by peer name. Defaults live in the type; see readme.md for the full field list."
  default     = {}
}

variable "shared_secrets" {
  description = "PSK per connection, keyed like connections (e.g. { aws-prod = \"...\" }). A \"<key>-backup\" fan-out (see backup_peer_gateway_ip) shares <key>'s PSK unless you also set its own. AWS peers: 8-64 chars, alphanumeric plus . and _, no leading zero."
  type        = map(string)
  sensitive   = true
  default     = {}
}

variable "bandwidth_size" {
  description = "Bandwidth in Mbit/s of each gateway EIP, used when the gateway is created (billed by traffic). It caps the whole VPN. Later changes are ignored: change it in place on the EIP bandwidth."
  type        = number
  default     = 10

  validation {
    condition     = var.bandwidth_size >= 1 && var.bandwidth_size <= 300
    error_message = "bandwidth_size must be between 1 and 300 Mbit/s."
  }
}

variable "availability_zones" {
  type        = list(string)
  default     = ["af-north-1a"]
  description = "Availability zones of the VPN gateway. The default is for af-north-1."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
