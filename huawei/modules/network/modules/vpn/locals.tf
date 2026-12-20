# ------------------------------------------------------------------
# Network / VPN module: local values
# ------------------------------------------------------------------
locals {

  enabled = length(var.connections) > 0 ? 1 : 0

  master_eip_id = local.enabled > 0 ? huaweicloud_vpn_gateway.this[0].master_eip[0].id : null
  slave_eip_id  = local.enabled > 0 ? huaweicloud_vpn_gateway.this[0].slave_eip[0].id : null

  connections = {
    for k, c in var.connections : k => merge(c, {

      tunnel_local_address = c.tunnel_local_address == null ? null : (
        can(regex("/", c.tunnel_local_address)) ? c.tunnel_local_address : "${c.tunnel_local_address}/${var.tunnel_prefix_length}"
      )
      tunnel_peer_address = c.tunnel_peer_address == null ? null : (
        can(regex("/", c.tunnel_peer_address)) ? c.tunnel_peer_address : "${c.tunnel_peer_address}/${var.tunnel_prefix_length}"
      )

      # Huawei numbers rules from 1 and the provider drops 0 as "empty", so a
      # 0 index is never sent and plans show a permanent 1 -> 0 diff.
      policy_rules = length(c.policy_rules) > 0 ? [
        for i, r in c.policy_rules : merge(r, { rule_index = coalesce(r.rule_index, i + 1) })
        ] : (
        c.vpn_type == "policy" && length(c.peer_subnets) > 0 ? [
          { rule_index = 1, source = var.local_subnets[0], destination = c.peer_subnets }
        ] : []
      )
    })
  }

  # Customer gateway per connection instance: the existing one, or ours.
  customer_gateway_ids = {
    for k, c in local.connection_instances : k => (
      c.customer_gateway_id != null ? c.customer_gateway_id : huaweicloud_vpn_customer_gateway.this[k].id
    )
  }

  connection_instances = merge([
    for key, c in local.connections : merge(
      # name_suffix labels the pair: <key>-primary / <key>-backup; no label without a backup
      { (key) = merge(c, { psk_key = key, name_suffix = c.backup_peer_gateway_ip == null ? "" : "-primary" }) },
      c.backup_peer_gateway_ip == null ? {} : {
        "${key}-backup" = merge(c, {
          peer_gateway_ip     = c.backup_peer_gateway_ip
          customer_gateway_id = c.backup_customer_gateway_id
          use_standby_eip     = true
          psk_key             = key
          name_suffix         = "" # the key already ends in -backup
          ha_role             = c.ha_role != null ? c.ha_role : "slave"
        })
      }
    )
  ]...)
}
