# ------------------------------------------------------------------
# Network / Peering module: outputs
# ------------------------------------------------------------------

output "lpg_ids" {
  description = "Map of peer name to local peering gateway OCID. The acceptor sends this to the requestor, who sets it as peer_lpg_id."
  value       = { for k, v in oci_core_local_peering_gateway.this : k => v.id }
}

output "peering_status" {
  description = "Map of peer name to peering status (NEW, PENDING, PEERED, REVOKED, INVALID)."
  value       = { for k, v in oci_core_local_peering_gateway.this : k => v.peering_status }
}

output "peer_advertised_cidrs" {
  description = "Map of peer name to the CIDRs the peer VCN advertises over the connection."
  value       = { for k, v in oci_core_local_peering_gateway.this : k => v.peer_advertised_cidr }
}

output "requestor_group_ids" {
  description = "Map of peer name to the requestor group OCID created here. The acceptor tenancy sets this as requestor_group_id."
  value       = { for k, v in oci_identity_group.requestor : k => v.id }
}
