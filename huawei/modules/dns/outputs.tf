# ------------------------------------------------------------------
# DNS module: outputs
# ------------------------------------------------------------------

output "zone_ids" {
  description = "Map of <zone>::<scope> to Huawei Cloud DNS zone ID."
  value       = { for key, zone in huaweicloud_dns_zone.this : key => zone.id }
}

output "recordset_ids" {
  description = "Map of <zone>::<scope>::<name>::<type> to DNS record-set ID."
  value       = { for key, recordset in huaweicloud_dns_recordset.this : key => recordset.id }
}

output "nameservers" {
  description = "Huawei Cloud public DNS nameservers; configure them with the registrar for GLOBAL zones."
  value       = local.public_nameservers
}

output "private_zone_ids" {
  description = "Map of PRIVATE zone keys to DNS zone IDs."
  value = {
    for key, zone in huaweicloud_dns_zone.this : key => zone.id
    if local.zones[key].scope == "PRIVATE"
  }
}

output "dns_inbound_endpoint_id" {
  description = "DNS Resolver inbound endpoint ID, or null when no endpoint is requested."
  value       = try(huaweicloud_dns_endpoint_assignment.inbound[0].id, null)
}

output "dns_inbound_endpoint_ips" {
  description = "Static private IP addresses of the DNS Resolver inbound endpoint, for Cloudflare Zero Trust conditional forwarding."
  value       = local.resolver_endpoint_ip_addresses
}
