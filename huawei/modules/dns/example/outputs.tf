# ------------------------------------------------------------------
# DNS example: outputs
# ------------------------------------------------------------------

output "zone_ids" {
  value       = module.dns.zone_ids
  description = "Map of zone and scope to zone ID."
}

output "dns_inbound_endpoint_ips" {
  value       = module.dns.dns_inbound_endpoint_ips
  description = "Private DNS resolver addresses for Cloudflare conditional forwarding."
}
