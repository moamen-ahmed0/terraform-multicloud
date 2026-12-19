# ------------------------------------------------------------------
# Network module: local values
# ------------------------------------------------------------------

locals {

  # ==================================================================
  #  Subnets (YAML-driven)
  # ==================================================================

  # subnets:      { <name> = { newbits, netnum, is_private } }
  # associations: { <route_table> = [<subnet name>, ...] }
  network_config = yamldecode(file(var.subnets_file))

  subnets      = local.network_config.subnets
  associations = local.network_config.associations

  # Flipped for lookup by subnet: { "cp-subnet" = "private", ... }
  subnet_route_table_map = merge([
    for rt_key, subnet_names in local.associations : {
      for subnet_name in subnet_names : subnet_name => rt_key
    }
  ]...)

  # ==================================================================
  #  Computed Subnets
  # ==================================================================

  computed_subnets = {
    for name, net in local.subnets : name => {
      cidr_block      = cidrsubnet(var.vcn_cidrs[0], net.newbits, net.netnum)
      dns_label       = try(net.dns_label, substr(replace(replace(name, "-subnet", ""), "-", ""), 0, 15)) # set dns_label to keep it on a rename
      is_private      = net.is_private
      route_table_key = local.subnet_route_table_map[name]
    }
  }

  # Route tables besides public/private
  extra_route_tables = {
    for name, rt in try(local.network_config.extra_route_tables, {}) : name => {
      nat_gateway     = try(rt.nat_gateway, true)
      service_gateway = try(rt.service_gateway, false)
    }
  }

  # ==================================================================
  #  VPN (vpn file: subnets, route_tables, connections)
  # ==================================================================

  vpn_config = var.vpn_file != null ? yamldecode(file(var.vpn_file)) : null

  vpn_route_tables = {
    for name, rt in try(local.vpn_config.route_tables, {}) : name => {
      nat_gateway     = try(rt.nat_gateway, true)
      service_gateway = try(rt.service_gateway, false)
      connections     = try(rt.connections, [])
      subnets         = try(rt.subnets, [])
    }
  }

  # VPN subnets are private; each sits on the route table that lists it
  vpn_subnets = {
    for name, net in try(local.vpn_config.subnets, {}) : name => {
      cidr_block  = cidrsubnet(var.vcn_cidrs[0], net.newbits, net.netnum)
      dns_label   = try(net.dns_label, substr(replace(replace(name, "-subnet", ""), "-", ""), 0, 15))
      route_table = one([for rt_name, rt in local.vpn_route_tables : rt_name if contains(rt.subnets, name)])
    }
  }

  # Single IPs become /32; oracle_subnets defaults to the subnets on its route tables
  vpn_connections = {
    for name, c in try(local.vpn_config.connections, {}) : name => {
      cpe_ip_address       = c.cpe_ip_address
      cpe_local_identifier = try(c.cpe_local_identifier, null) # default: cpe_ip_address
      peer_cidrs           = [for x in c.peer_cidrs : strcontains(x, "/") ? x : "${x}/32"]
      static_routes        = try(c.static_routes, null) # default: peer_cidrs
      oracle_subnets       = try(c.oracle_subnets, flatten([for rt in local.vpn_route_tables : rt.subnets if contains(rt.connections, name)]))
      ike_version          = try(c.ike_version, "V2")
      routing              = try(c.routing, "POLICY")
      tunnel_names         = try(c.tunnel_names, null)
      phase_one            = try(c.phase_one, null)
      phase_two            = try(c.phase_two, null)
    }
  }

  proxies = {
    for name, p in try(local.vpn_config.proxies, {}) : name => {
      subnet     = p.subnet
      private_ip = try(p.private_ip, null)
      forwards   = p.forwards
    }
  }

  # NAT / Service GW rules for extra and VPN route tables
  nat_rule = {
    description       = "Outbound internet via NAT GW"
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = module.vcn.nat_gateway_id
  }

  service_rule = {
    description       = "OCI services via Service GW"
    destination       = module.vcn.all_oci_services_cidr
    destination_type  = "SERVICE_CIDR_BLOCK"
    network_entity_id = module.vcn.service_gateway_id
  }

  # ==================================================================
  #  Peering routes (peer CIDRs via the LPG), grouped by route table
  # ==================================================================
  peering_routes = {
    for rt_key in distinct(flatten([for p in var.peerings : p.route_table_keys])) :
    rt_key => flatten([
      for name, p in var.peerings : [
        for cidr in p.peer_cidrs : {
          description       = "Peer ${name} via LPG"
          destination       = cidr
          destination_type  = "CIDR_BLOCK"
          network_entity_id = module.peering.lpg_ids[name]
        }
      ] if contains(p.route_table_keys, rt_key)
    ])
  }

  # ==================================================================
  #  Tags
  # ==================================================================

  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "network"
  }

  # Applied as OCI defined tags under the governance tag namespace (var.tag_namespace); none when false.
  defined_tags = var.use_defined_tags ? { for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v } : {}
}
