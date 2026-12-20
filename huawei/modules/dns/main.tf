# ------------------------------------------------------------------
# DNS module: resources
# ------------------------------------------------------------------

# ==================================================================
# Data sources
# ==================================================================
data "huaweicloud_dns_nameservers" "public" {
  type = "public"
}

# The inbound endpoint is always deployed to this dedicated subnet in the
# VPC supplied to the DNS module.
data "huaweicloud_vpc_subnets" "dns_endpoints" {
  # local.has_private is derived from the static zones file. Do not include
  # var.vpc_id here: callers commonly create the VPC in the same apply, so
  # its ID is unknown during planning.
  count = local.has_private ? 1 : 0

  region = var.region
  name   = var.endpoints_subnet_name
  vpc_id = var.vpc_id
}

# ==================================================================
# Zones and record sets
# ==================================================================
resource "huaweicloud_dns_zone" "this" {
  for_each = local.zones

  region      = var.region
  name        = "${each.value.name}."
  zone_type   = lower(each.value.scope) == "private" ? "private" : "public"
  description = "Managed by Terraform (${var.environment})"
  tags        = local.common_tags

  dynamic "router" {
    for_each = each.value.scope == "PRIVATE" ? [var.vpc_id] : []

    content {
      router_id     = router.value
      router_region = var.region
    }
  }

  lifecycle {
    precondition {
      condition     = contains(["GLOBAL", "PRIVATE"], each.value.scope)
      error_message = "Each zone scope must be GLOBAL or PRIVATE."
    }

    precondition {
      condition     = each.value.zone_type == "PRIMARY"
      error_message = "Huawei Cloud DNS does not support OCI SECONDARY zones; set zone_type to PRIMARY."
    }

    precondition {
      condition     = each.value.scope != "PRIVATE" || var.vpc_id != null
      error_message = "vpc_id is required when zones_file contains a PRIVATE zone."
    }
  }
}

resource "huaweicloud_dns_recordset" "this" {
  for_each = local.records

  region  = var.region
  zone_id = huaweicloud_dns_zone.this[each.value.zone_key].id
  name    = each.value.name
  type    = each.value.type
  ttl     = each.value.ttl
  records = each.value.records
  tags    = local.common_tags

  lifecycle {
    precondition {
      condition = contains(
        ["A", "AAAA", "CNAME", "MX", "TXT", "SRV", "CAA"],
        each.value.type
      )
      error_message = "Supported record types are A, AAAA, CNAME, MX, TXT, SRV, and CAA."
    }

    precondition {
      condition     = local.zones[each.value.zone_key].scope != "PRIVATE" || each.value.type != "CAA"
      error_message = "The Huawei Cloud provider supports CAA record sets only in public DNS zones."
    }
  }
}

# ==================================================================
# Inbound resolver endpoint
# ==================================================================
resource "huaweicloud_dns_endpoint_assignment" "inbound" {
  count = local.create_resolver_endpoint ? 1 : 0

  region    = var.region
  name      = "${local.base_name}-dns-inbound"
  direction = "inbound"

  dynamic "assignments" {
    for_each = local.resolver_endpoint_assignments

    content {
      subnet_id  = assignments.value.subnet_id
      ip_address = assignments.value.ip_address
    }
  }

  lifecycle {
    precondition {
      condition     = local.dns_endpoints_subnet != null
      error_message = "The VPC must contain exactly one subnet named ${var.endpoints_subnet_name} when creating an inbound endpoint."
    }
  }
}
