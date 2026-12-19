# ------------------------------------------------------------------
# Network module: resources
# ------------------------------------------------------------------

# ==================================================================
# VCN
# ==================================================================

module "vcn" {
  source = "./modules/vcn"

  compartment_id = var.compartment_id
  vcn_cidrs      = var.vcn_cidrs
  environment    = var.environment
  name_prefix    = var.name_prefix
  defined_tags   = local.defined_tags
}

# ==================================================================
# Flow Logs
# ==================================================================

module "flow_logs" {
  source = "./modules/flow-logs"

  environment = var.environment

  name_prefix    = var.name_prefix
  compartment_id = var.compartment_id
  vcn_id         = module.vcn.vcn_id
  defined_tags   = local.defined_tags
}

# ==================================================================
# Peering - same-region cross-tenancy VCN peering
# ==================================================================

module "peering" {
  source = "./modules/peering"

  compartment_id = var.compartment_id
  tenancy_id     = var.tenancy_id
  vcn_id         = module.vcn.vcn_id
  environment    = var.environment
  name_prefix    = var.name_prefix
  defined_tags   = local.defined_tags

  peerings = {
    for k, v in var.peerings : k => {
      role                     = v.role
      peer_tenancy_id          = v.peer_tenancy_id
      peer_lpg_id              = v.peer_lpg_id
      peer_cidrs               = v.peer_cidrs
      requestor_group_name     = v.requestor_group_name
      requestor_group_id       = v.requestor_group_id
      create_requestor_group   = v.create_requestor_group
      requestor_group_user_ids = v.requestor_group_user_ids
      create_policy            = v.create_policy
    }
  }
}

# ==================================================================
# Route Tables
# ==================================================================

module "route_tables" {
  source = "./modules/route-tables"

  compartment_id = var.compartment_id
  vcn_id         = module.vcn.vcn_id
  defined_tags   = local.defined_tags

  route_tables = merge(
    {
      "public" = {
        rules = concat([
          {
            description       = "Internet access via IGW"
            destination       = "0.0.0.0/0"
            destination_type  = "CIDR_BLOCK"
            network_entity_id = module.vcn.internet_gateway_id
          },
        ], lookup(local.peering_routes, "public", []))
      }

      "private" = {
        rules = concat([
          {
            description       = "Outbound internet via NAT GW"
            destination       = "0.0.0.0/0"
            destination_type  = "CIDR_BLOCK"
            network_entity_id = module.vcn.nat_gateway_id
          },
          {
            description       = "OCI services via Service GW"
            destination       = module.vcn.all_oci_services_cidr
            destination_type  = "SERVICE_CIDR_BLOCK"
            network_entity_id = module.vcn.service_gateway_id
          },
        ], lookup(local.peering_routes, "private", []))
      }
    },

    # Extra route tables from the network file
    {
      for name, rt in local.extra_route_tables : name => {
        rules = concat(
          rt.nat_gateway ? [local.nat_rule] : [],
          rt.service_gateway ? [local.service_rule] : [],
          lookup(local.peering_routes, name, [])
        )
      }
    },
  )
}

# ==================================================================
# VPN - subnets, route tables and site-to-site IPSec (vpn file)
# ==================================================================
module "vpn" {
  source = "./modules/vpn"

  compartment_id   = var.compartment_id
  vcn_id           = module.vcn.vcn_id
  environment      = var.environment
  name_prefix      = var.name_prefix
  defined_tags     = local.defined_tags
  dhcp_options_id  = module.vcn.default_dhcp_options_id
  security_list_id = module.subnets.private_security_list_id


  route_tables = {
    for name, rt in local.vpn_route_tables : name => {
      connections = rt.connections
      gateway_rules = concat(
        rt.nat_gateway ? [local.nat_rule] : [],
        rt.service_gateway ? [local.service_rule] : []
      )
      peering_rules = lookup(local.peering_routes, name, [])
    }
  }

  subnets = local.vpn_subnets

  # nginx proxies; SSH private keys go to the vault
  proxies                   = local.proxies
  proxy_allowed_cidrs       = var.vcn_cidrs
  vault_id                  = var.vault_id
  vault_management_endpoint = var.vault_management_endpoint

  connections = {
    for name, c in local.vpn_connections : name => {
      cpe_ip_address       = c.cpe_ip_address
      cpe_local_identifier = c.cpe_local_identifier
      static_routes        = c.static_routes != null ? c.static_routes : c.peer_cidrs # unused under POLICY, but OCI rejects an empty list
      tunnel_names         = c.tunnel_names
      ike_version          = c.ike_version
      routing              = c.routing

      # POLICY: must match the peer's selectors
      encryption_domain = c.routing == "POLICY" ? {
        oracle_traffic_selector = [for s in c.oracle_subnets : local.vpn_subnets[s].cidr_block]
        cpe_traffic_selector    = c.peer_cidrs
      } : null

      phase_one = c.phase_one
      phase_two = c.phase_two
    }
  }
}

# ==================================================================
# Subnets
# ==================================================================

module "subnets" {
  source = "./modules/subnets"

  environment = var.environment

  name_prefix     = var.name_prefix
  compartment_id  = var.compartment_id
  vcn_id          = module.vcn.vcn_id
  vcn_cidrs       = var.vcn_cidrs
  dhcp_options_id = module.vcn.default_dhcp_options_id
  defined_tags    = local.defined_tags

  subnets = {
    for k, v in local.computed_subnets : k => {
      cidr_block     = v.cidr_block
      dns_label      = v.dns_label
      is_private     = v.is_private
      route_table_id = module.route_tables.route_table_ids[v.route_table_key]
    }
  }
}
