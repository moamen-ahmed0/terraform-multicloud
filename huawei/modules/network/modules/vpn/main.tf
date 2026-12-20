# ------------------------------------------------------------------
# Network / VPN module: resources
# ------------------------------------------------------------------

# ==================================================================
# VPN — site-to-site IPsec
# ==================================================================

# ==================================================================
# VPN Gateway
# ==================================================================
resource "huaweicloud_vpn_gateway" "this" {
  count = local.enabled # one gateway for all peers; none when there are no connections

  name               = "${local.base_name}-${var.name}-vpn-gw"
  vpc_id             = var.vpc_id
  connect_subnet     = var.connect_subnet_id
  local_subnets      = var.local_subnets
  availability_zones = var.availability_zones
  flavor             = "Professional1"
  attachment_type    = "vpc"
  network_type       = "public"

  master_eip {
    type           = "5_bgp"
    bandwidth_name = "${local.base_name}-${var.name}-vpn-gw-master-bw"
    bandwidth_size = var.bandwidth_size
    charge_mode    = "traffic"
  }

  # Billed, but carries no traffic unless a connection asks for it.
  slave_eip {
    type           = "5_bgp"
    bandwidth_name = "${local.base_name}-${var.name}-vpn-gw-slave-bw"
    bandwidth_size = var.bandwidth_size
    charge_mode    = "traffic"
  }

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-${var.name}-vpn-gw"
  })

  # Changing bandwidth_size here would replace the whole gateway (new public
  # IPs, peers reconfigured). Set at creation, then change it in place on the
  # EIP bandwidth (console or `hcloud EIP UpdateBandwidth`).
  lifecycle {
    ignore_changes = [master_eip[0].bandwidth_size, slave_eip[0].bandwidth_size]
  }
}

# ==================================================================
# Customer Gateway
# ==================================================================
resource "huaweicloud_vpn_customer_gateway" "this" {
  # one per peer, two when backup_peer_gateway_ip is set; none for a peer
  # that uses an existing customer gateway (customer_gateway_id)
  for_each = { for k, c in local.connection_instances : k => c if c.customer_gateway_id == null }

  name     = "${local.base_name}-${var.name}-${each.key}-cgw"
  id_type  = each.value.peer_id_type
  id_value = each.value.peer_gateway_ip # their endpoint, not ours

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-${var.name}-${each.key}-cgw"
  })
}

# ==================================================================
# VPN Connection
# ==================================================================
resource "huaweicloud_vpn_connection" "this" {
  for_each = local.connection_instances # one per peer, two when backup_peer_gateway_ip is set

  # <env>-<connection key>[-primary]-vpn: the key already names the peer, and the gateway
  # carries var.name. With a backup peer the pair is <key>-primary-vpn / <key>-backup-vpn.
  # Renaming a connection is an in-place update; the tunnel stays up.
  name = "${local.base_name}-${each.key}${each.value.name_suffix}-vpn"

  # our side / their side
  gateway_id          = huaweicloud_vpn_gateway.this[0].id
  customer_gateway_id = local.customer_gateway_ids[each.key]

  # the EIP id, not the address
  gateway_ip = each.value.use_standby_eip ? local.slave_eip_id : local.master_eip_id

  vpn_type = each.value.vpn_type

  # Falls back to the main connection's PSK when this instance (a "-backup"
  # fan-out) has no PSK of its own — one shared key covers both tunnels
  # unless you give the backup a different one.
  psk = lookup(var.shared_secrets, each.key, lookup(var.shared_secrets, each.value.psk_key, null))

  peer_subnets = each.value.peer_subnets

  # Static only; null under policy.
  tunnel_local_address = each.value.tunnel_local_address
  tunnel_peer_address  = each.value.tunnel_peer_address

  ha_role    = each.value.ha_role
  enable_nqa = each.value.enable_nqa

  # Omit the block to keep Huawei's default proposal.
  dynamic "ikepolicy" {
    for_each = each.value.ikepolicy != null ? [each.value.ikepolicy] : []

    content {
      ike_version              = ikepolicy.value.ike_version
      authentication_algorithm = ikepolicy.value.authentication_algorithm
      encryption_algorithm     = ikepolicy.value.encryption_algorithm
      dh_group                 = ikepolicy.value.dh_group
      lifetime_seconds         = ikepolicy.value.lifetime_seconds
      authentication_method    = ikepolicy.value.authentication_method
      local_id_type            = ikepolicy.value.local_id_type
      local_id                 = ikepolicy.value.local_id
      peer_id_type             = ikepolicy.value.peer_id_type
      peer_id                  = ikepolicy.value.peer_id
      phase1_negotiation_mode  = ikepolicy.value.phase1_negotiation_mode # v1 only
    }
  }

  dynamic "ipsecpolicy" {
    for_each = each.value.ipsecpolicy != null ? [each.value.ipsecpolicy] : []

    content {
      authentication_algorithm = ipsecpolicy.value.authentication_algorithm
      encryption_algorithm     = ipsecpolicy.value.encryption_algorithm
      pfs                      = ipsecpolicy.value.pfs
      lifetime_seconds         = ipsecpolicy.value.lifetime_seconds
      encapsulation_mode       = ipsecpolicy.value.encapsulation_mode
      transform_protocol       = ipsecpolicy.value.transform_protocol
    }
  }

  # One SA per selector pair. Only read when vpn_type = "policy".
  dynamic "policy_rules" {
    for_each = each.value.policy_rules

    content {
      rule_index  = policy_rules.value.rule_index
      source      = policy_rules.value.source
      destination = policy_rules.value.destination
    }
  }

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-${each.key}${each.value.name_suffix}-vpn"
  })

  lifecycle {
    precondition {
      condition     = contains(["static", "policy"], each.value.vpn_type)
      error_message = "${each.key}: vpn_type must be static or policy."
    }

    precondition {
      condition     = can(cidrhost("${each.value.peer_gateway_ip}/32", 0))
      error_message = "${each.key}: peer_gateway_ip must be a valid IPv4 address."
    }

    precondition {
      condition     = each.value.vpn_type != "static" || (each.value.tunnel_local_address != null && each.value.tunnel_peer_address != null)
      error_message = "${each.key}: static routing requires both tunnel addresses."
    }

    precondition {
      condition     = each.value.vpn_type != "policy" || length(each.value.policy_rules) > 0
      error_message = "${each.key}: policy routing requires at least one policy rule."
    }

    precondition {
      condition     = each.value.vpn_type == "policy" || length(each.value.peer_subnets) > 0
      error_message = "${each.key}: static routing requires at least one peer subnet."
    }

    precondition {
      condition     = contains(["ip", "fqdn"], each.value.peer_id_type)
      error_message = "${each.key}: peer_id_type must be ip or fqdn."
    }

    precondition {
      condition     = contains(keys(var.shared_secrets), each.key) || contains(keys(var.shared_secrets), each.value.psk_key)
      error_message = "${each.key}: a matching pre-shared key is required (its own, or ${each.value.psk_key}'s to share)."
    }
  }
}
