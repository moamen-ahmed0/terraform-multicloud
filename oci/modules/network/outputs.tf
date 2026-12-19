# ------------------------------------------------------------------
# Network module: outputs
# ------------------------------------------------------------------

output "vcn_id" {
  description = "OCID of the VCN."
  value       = module.vcn.vcn_id
}

output "subnet_ids" {
  description = "Map of subnet name to OCID."
  value       = merge(module.subnets.subnet_ids, module.vpn.subnet_ids)
}

output "oracle_vpn_public_ips" {
  description = "Our Oracle-side VPN endpoint IPs, keyed \"<peer>-<tunnel>\". Send each peer their own pair."
  value       = { for k, v in module.vpn.tunnels : k => v.oracle_ip }
}

output "route_table_ids" {
  description = "Map of route table name to OCID."
  value       = merge(module.route_tables.route_table_ids, module.vpn.route_table_ids)
}

output "peering_lpg_ids" {
  description = "Map of peer name to local peering gateway OCID. The acceptor sends this to the requestor, who sets it as peer_lpg_id."
  value       = module.peering.lpg_ids
}

output "peering_status" {
  description = "Map of peer name to peering status (NEW, PENDING, PEERED, REVOKED, INVALID)."
  value       = module.peering.peering_status
}

output "peering_requestor_group_ids" {
  description = "Map of peer name to the requestor group OCID created by this module. The acceptor tenancy sets this as requestor_group_id."
  value       = module.peering.requestor_group_ids
}

output "vpn_proxies" {
  description = "Per VPN proxy: private IP, listen ports and the Vault secret holding its SSH private key."
  value       = module.vpn.proxies
}
