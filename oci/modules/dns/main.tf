# ------------------------------------------------------------------
# DNS module: resources
# ------------------------------------------------------------------

# ==================================================================
# Locals
# ==================================================================

locals {
  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "dns"
  }

  defined_tags = var.use_defined_tags ? {
    for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v
  } : {}

  # Support GLOBAL and PRIVATE zones with the same name.
  zones = {
    for z in yamldecode(file(var.zones_file)).zones :
    "${z.name}::${upper(coalesce(try(z.scope, null), "GLOBAL"))}" => z
  }

  # Identify private zones.
  zone_scope    = { for k, z in local.zones : k => upper(coalesce(try(z.scope, null), "GLOBAL")) }
  private_zones = [for k, s in local.zone_scope : k if s == "PRIVATE"]
  has_private   = length(local.private_zones) > 0

  # Use one DNS view for all private zones.
  view_id = local.has_private ? oci_dns_view.private[0].id : null

  # Create the resolver endpoint for private DNS.
  create_resolver_endpoint = local.has_private && var.resolver_endpoint_subnet_id != null

  # Collect records from GLOBAL zones.
  global_records = {
    for k, z in local.zones : z.name => try(z.records, [])
    if local.zone_scope[k] == "GLOBAL"
  }

  # Inherit GLOBAL records into matching PRIVATE zones.
  zone_records = {
    for k, z in local.zones : k => (
      local.zone_scope[k] == "PRIVATE" && contains(keys(local.global_records), z.name)
      ? concat(
        [
          for g in local.global_records[z.name] : g
          if !contains([for p in try(z.records, []) : "${p.name}::${p.type}"], "${g.name}::${g.type}")
        ],
        try(z.records, [])
      )
      : try(z.records, [])
    )
  }

  # Flatten records into unique RRSets.
  records = merge([
    for zone_key, zone in local.zones : {
      for rec in local.zone_records[zone_key] :
      "${zone_key}::${rec.name}::${rec.type}" => {
        zone_key = zone_key
        domain   = contains(["@", ""], rec.name) ? zone.name : "${rec.name}.${zone.name}"
        rtype    = rec.type
        ttl      = try(rec.ttl, 300)
        rdata    = rec.values
      }
    }
  ]...)
}

# ==================================================================
# Private DNS View + VCN Resolver
# ==================================================================
resource "oci_dns_view" "private" {
  count = local.has_private ? 1 : 0

  compartment_id = var.compartment_id
  scope          = "PRIVATE"
  display_name   = "${local.base_name}-private-view"
  defined_tags   = local.defined_tags
}

data "oci_core_vcn_dns_resolver_association" "this" {
  count = local.has_private ? 1 : 0

  vcn_id = var.vcn_id
}

resource "oci_dns_resolver" "vcn" {
  count = local.has_private ? 1 : 0

  resolver_id = data.oci_core_vcn_dns_resolver_association.this[0].dns_resolver_id
  scope       = "PRIVATE"

  attached_views {
    view_id = oci_dns_view.private[0].id
  }
}

# ==================================================================
# DNS Listening Endpoint
# ==================================================================
# Provides a private IP for clients outside the VCN to query private DNS.
data "oci_core_vcn" "this" {
  count = local.create_resolver_endpoint ? 1 : 0

  vcn_id = var.vcn_id
}

resource "oci_core_network_security_group" "dns_listener" {
  count = local.create_resolver_endpoint ? 1 : 0

  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "${local.base_name}-dns-listener-nsg"
  defined_tags   = local.defined_tags
}

resource "oci_core_network_security_group_security_rule" "dns_ingress" {
  for_each = local.create_resolver_endpoint ? {
    for pair in setproduct(["6", "17"], data.oci_core_vcn.this[0].cidr_blocks) :
    "${pair[0]}-${pair[1]}" => {
      protocol = pair[0]
      cidr     = pair[1]
    }
  } : {}

  network_security_group_id = oci_core_network_security_group.dns_listener[0].id
  direction                 = "INGRESS"
  protocol                  = each.value.protocol
  source                    = each.value.cidr
  source_type               = "CIDR_BLOCK"
  description               = "DNS from the VCN"

  dynamic "tcp_options" {
    for_each = each.value.protocol == "6" ? [1] : []

    content {
      destination_port_range {
        min = 53
        max = 53
      }
    }
  }

  dynamic "udp_options" {
    for_each = each.value.protocol == "17" ? [1] : []

    content {
      destination_port_range {
        min = 53
        max = 53
      }
    }
  }
}

resource "oci_dns_resolver_endpoint" "listener" {
  count = local.create_resolver_endpoint ? 1 : 0

  name          = "${replace(var.environment, "-", "_")}_dns_listener"
  resolver_id   = data.oci_core_vcn_dns_resolver_association.this[0].dns_resolver_id
  subnet_id     = var.resolver_endpoint_subnet_id
  scope         = "PRIVATE"
  is_listening  = true
  is_forwarding = false
  nsg_ids       = [oci_core_network_security_group.dns_listener[0].id]
}

# ==================================================================
# DNS Zones
# ==================================================================
resource "oci_dns_zone" "this" {
  for_each = local.zones

  compartment_id = var.compartment_id
  name           = each.value.name
  zone_type      = coalesce(try(each.value.zone_type, null), "PRIMARY")
  scope          = local.zone_scope[each.key]
  view_id        = local.zone_scope[each.key] == "PRIVATE" ? local.view_id : null
  defined_tags   = local.defined_tags
}

# ==================================================================
# DNS Record Sets
# ==================================================================
resource "oci_dns_rrset" "this" {
  for_each = local.records

  zone_name_or_id = oci_dns_zone.this[each.value.zone_key].id
  domain          = each.value.domain
  rtype           = each.value.rtype

  view_id = local.zone_scope[each.value.zone_key] == "PRIVATE" ? local.view_id : null

  dynamic "items" {
    for_each = each.value.rdata

    content {
      domain = each.value.domain
      rtype  = each.value.rtype
      ttl    = each.value.ttl
      rdata  = items.value
    }
  }
}
