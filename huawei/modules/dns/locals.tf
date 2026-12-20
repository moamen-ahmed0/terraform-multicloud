# ------------------------------------------------------------------
# DNS module: local values
# ------------------------------------------------------------------
locals {
  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "dns"
    Team        = "platform-infrastructure"
  }

  # Keying by name and scope permits a GLOBAL and PRIVATE zone to share a name.
  zones = {
    for z in yamldecode(file(var.zones_file)).zones :
    "${trimsuffix(z.name, ".")}::${upper(coalesce(try(z.scope, null), "GLOBAL"))}" => {
      name      = trimsuffix(z.name, ".")
      scope     = upper(coalesce(try(z.scope, null), "GLOBAL"))
      zone_type = upper(coalesce(try(z.zone_type, null), "PRIMARY"))
      records   = try(z.records, [])
    }
  }

  private_zone_keys = [for key, zone in local.zones : key if zone.scope == "PRIVATE"]
  has_private       = length(local.private_zone_keys) > 0

  dns_endpoints_subnet = try(one(data.huaweicloud_vpc_subnets.dns_endpoints[0].subnets), null)

  create_resolver_endpoint = local.has_private

  resolver_endpoint_ip_addresses = local.dns_endpoints_subnet == null ? [] : [
    cidrhost(local.dns_endpoints_subnet.cidr, 10),
    cidrhost(local.dns_endpoints_subnet.cidr, 11),
  ]

  global_records = {
    for _, zone in local.zones : zone.name => zone.records
    if zone.scope == "GLOBAL"
  }

  # PRIVATE zones inherit GLOBAL records of the same name unless that name/type
  # is explicitly set in the PRIVATE zone.
  zone_records = {
    for key, zone in local.zones : key => (
      zone.scope == "PRIVATE" && contains(keys(local.global_records), zone.name)
      ? concat(
        [
          for record in local.global_records[zone.name] : record
          if !contains(
            [for private_record in zone.records : "${private_record.name}::${upper(private_record.type)}"],
            "${record.name}::${upper(record.type)}"
          )
        ],
        zone.records
      )
      : zone.records
    )
  }

  records = merge([
    for zone_key, zone in local.zones : {
      for record in local.zone_records[zone_key] :
      "${zone_key}::${record.name}::${upper(record.type)}" => {
        zone_key = zone_key
        name     = contains(["@", ""], record.name) ? "${zone.name}." : "${trimsuffix(record.name, ".")}.${zone.name}."
        type     = upper(record.type)
        ttl      = try(record.ttl, 300)
        records  = record.values
      }
    }
  ]...)

  resolver_endpoint_assignments = [
    for ip_address in local.resolver_endpoint_ip_addresses : {
      subnet_id  = local.dns_endpoints_subnet.id
      ip_address = ip_address
    }
  ]

  public_nameservers = flatten([
    for nameserver in data.huaweicloud_dns_nameservers.public.nameservers : [
      for record in nameserver.ns_records : record.hostname
    ]
  ])
}
