# ------------------------------------------------------------------
# DNS module: outputs
# ------------------------------------------------------------------
output "zone_ids" {
  description = "Map of zone (domain) name to zone OCID."
  value       = { for name, z in oci_dns_zone.this : name => z.id }
}

output "zone_nameservers" {
  description = "Map of zone name to its assigned NS hostnames — set these at your registrar."
  value       = { for name, z in oci_dns_zone.this : name => [for ns in z.nameservers : ns.hostname] }
}

output "rrset_ids" {
  description = "Map of RRSet key (\"<zone>::<name>::<type>\") to RRSet OCID."
  value       = { for k, r in oci_dns_rrset.this : k => r.id }
}

output "dns_listener_ip" {
  description = "IP of the DNS listening endpoint — point external clients' DNS at this. Null when no endpoint is created."
  value       = try(oci_dns_resolver_endpoint.listener[0].listening_address, null)
}

output "private_view_id" {
  description = "OCID of the private view holding the PRIVATE zones — null when the zones file declares none."
  value       = local.view_id
}
