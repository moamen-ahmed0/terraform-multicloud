# ------------------------------------------------------------------
# Network / Subnets module: resources
# ------------------------------------------------------------------
resource "huaweicloud_vpc_subnet" "this" {
  for_each = var.subnets

  name        = each.key
  vpc_id      = var.vpc_id
  cidr        = each.value.cidr
  gateway_ip  = each.value.gateway_ip
  dhcp_enable = true

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-${each.key}"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# Network ACLs
# ==================================================================
locals {
  private_subnet_ids = [
    for name, subnet in huaweicloud_vpc_subnet.this : subnet.id if var.subnets[name].is_private
  ]

  public_subnet_ids = [
    for name, subnet in huaweicloud_vpc_subnet.this : subnet.id if !var.subnets[name].is_private
  ]

  # Private ACL rules for the VPN peers: every protocol x every peer, in
  # protocol order, so the TCP rules keep their names and positions.
  vpn_peer_rules = flatten([
    for protocol in var.vpn_peer_protocols : [
      for index, cidr in var.vpn_peer_cidrs : { protocol = protocol, index = index, cidr = cidr }
    ]
  ])
}

# ==================================================================
# Private - intra-VPC traffic only
# ==================================================================
# Subnet-level policy for the private tier. Skipped when no private subnets exist.
resource "huaweicloud_vpc_network_acl" "private" {
  count = length(local.private_subnet_ids) > 0 ? 1 : 0

  name        = "${local.base_name}-private-acl"
  description = "Private tier - intra-VPC traffic only"
  tags        = var.common_tags

  # Subnets this ACL is applied to.
  dynamic "associated_subnets" {
    for_each = local.private_subnet_ids
    content {
      subnet_id = associated_subnets.value
    }
  }

  ingress_rules {
    name              = "allow-vpc-tcp"
    description       = "TCP from VPC"
    action            = "allow"      # allow / deny
    protocol          = "tcp"        # tcp / udp / icmp / icmpv6 / any / 0-255
    ip_version        = 4            # 4 IPv4 / 6 IPv6
    source_ip_address = var.vpc_cidr # who may connect
    destination_port  = "1-65535"    # single port, range, or comma list like "80,443"
  }

  # Networks behind the site-to-site VPN (e.g. AWS reaching a replica).
  # One rule per protocol in vpn_peer_protocols (default: TCP only) and
  # peer, TCP rules first. Security groups still decide which ports each
  # resource accepts.
  dynamic "ingress_rules" {
    for_each = local.vpn_peer_rules
    content {
      name              = "allow-vpn-peer-${ingress_rules.value.protocol}-${ingress_rules.value.index}"
      description       = "${upper(ingress_rules.value.protocol)} from VPN peer ${ingress_rules.value.cidr}"
      action            = "allow"
      protocol          = ingress_rules.value.protocol
      ip_version        = 4
      source_ip_address = ingress_rules.value.cidr
      destination_port  = ingress_rules.value.protocol == "icmp" ? null : "1-65535" # ICMP has no ports
    }
  }

  egress_rules {
    name                   = "allow-all-egress"
    description            = "Allow all egress"
    action                 = "allow"
    protocol               = "any"
    ip_version             = 4
    destination_ip_address = "0.0.0.0/0"
  }
}

# ==================================================================
# Public - HTTP/HTTPS from internet
# ==================================================================
# Same policy as the private ACL, plus HTTP/HTTPS from the internet.
resource "huaweicloud_vpc_network_acl" "public" {
  count = length(local.public_subnet_ids) > 0 ? 1 : 0

  name        = "${local.base_name}-public-acl"
  description = "Public tier - HTTP/HTTPS from internet"
  tags        = var.common_tags

  # Subnets this ACL is applied to.
  dynamic "associated_subnets" {
    for_each = local.public_subnet_ids
    content {
      subnet_id = associated_subnets.value
    }
  }

  ingress_rules {
    name              = "allow-http"
    description       = "HTTP from internet"
    action            = "allow"
    protocol          = "tcp"
    ip_version        = 4
    source_ip_address = "0.0.0.0/0"
    destination_port  = "80"
  }

  ingress_rules {
    name              = "allow-https"
    description       = "HTTPS from internet"
    action            = "allow"
    protocol          = "tcp"
    ip_version        = 4
    source_ip_address = "0.0.0.0/0"
    destination_port  = "443"
  }

  # For a public CCE control-plane subnet's kube-apiserver.
  ingress_rules {
    name              = "allow-cce-apiserver"
    description       = "CCE apiserver from internet"
    action            = "allow"
    protocol          = "tcp"
    ip_version        = 4
    source_ip_address = "0.0.0.0/0"
    destination_port  = "5443"
  }

  ingress_rules {
    name              = "allow-vpc-tcp"
    description       = "TCP from VPC"
    action            = "allow"
    protocol          = "tcp"
    ip_version        = 4
    source_ip_address = var.vpc_cidr
    destination_port  = "1-65535"
  }

  egress_rules {
    name                   = "allow-all-egress"
    description            = "Allow all egress"
    action                 = "allow"
    protocol               = "any"
    ip_version             = 4
    destination_ip_address = "0.0.0.0/0"
  }
}
