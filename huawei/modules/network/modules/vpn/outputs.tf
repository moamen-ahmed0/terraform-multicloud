# ------------------------------------------------------------------
# Network / VPN module: outputs
# ------------------------------------------------------------------
output "gateway_id" {
  description = "ID of the VPN gateway, or null when no connections are defined."
  value       = length(huaweicloud_vpn_gateway.this) > 0 ? huaweicloud_vpn_gateway.this[0].id : null
}

output "gateway_master_eip" {
  description = "Our public endpoint. This is the address the peer dials."
  value       = length(huaweicloud_vpn_gateway.this) > 0 ? huaweicloud_vpn_gateway.this[0].master_eip[0].ip_address : null
}

output "gateway_standby_eip" {
  description = "Standby endpoint. Billed, but idle unless a connection uses it."
  value       = length(huaweicloud_vpn_gateway.this) > 0 ? huaweicloud_vpn_gateway.this[0].slave_eip[0].ip_address : null
}

output "gateway_status" {
  description = "Status of the VPN gateway."
  value       = length(huaweicloud_vpn_gateway.this) > 0 ? huaweicloud_vpn_gateway.this[0].status : null
}

output "customer_gateway_ids" {
  description = "Map of connection name to customer gateway ID."
  value       = local.customer_gateway_ids
}

output "connection_ids" {
  description = "Map of connection name to VPN connection ID."
  value       = { for k, v in huaweicloud_vpn_connection.this : k => v.id }
}

output "connections" {
  description = <<-EOT
    Per-connection detail to hand to the peer: the addresses each side dials,
    the routing mode and the live status. Pre-shared keys are NOT here — send
    those over a secure channel.

    ACTIVE means IKE negotiated, not that traffic flows. Routes and security
    groups are checked separately.
  EOT
  value = {
    for k, v in huaweicloud_vpn_connection.this : k => {
      connection_id   = v.id
      status          = v.status
      vpn_type        = v.vpn_type
      our_gateway_ip  = length(huaweicloud_vpn_gateway.this) > 0 ? (local.connection_instances[k].use_standby_eip ? huaweicloud_vpn_gateway.this[0].slave_eip[0].ip_address : huaweicloud_vpn_gateway.this[0].master_eip[0].ip_address) : null
      peer_gateway_ip = local.connection_instances[k].peer_gateway_ip
      peer_subnets    = v.peer_subnets
      tunnel_local    = v.tunnel_local_address
      tunnel_peer     = v.tunnel_peer_address
    }
  }
}
