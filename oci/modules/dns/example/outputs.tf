# ------------------------------------------------------------------
# DNS example: outputs
# ------------------------------------------------------------------

output "zone_ids" {
  value       = module.dns.zone_ids
  description = "Map of zone name → OCID"
}

output "zone_nameservers" {
  value       = module.dns.zone_nameservers
  description = "Map of zone name → NS hostnames to set at the registrar"
}
