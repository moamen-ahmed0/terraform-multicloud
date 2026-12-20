# ------------------------------------------------------------------
# Network module: local values
# ------------------------------------------------------------------
locals {
  subnets = yamldecode(file(var.subnets_file)).subnets
  vpn     = yamldecode(file(var.vpn_file)).vpn

  # Every peer subnet across the VPN connections, once each
  vpn_peer_cidrs = distinct(flatten([for c in values(local.vpn.connections) : c.peer_subnets]))

  # Protocols the private ACL allows from those peers (vpn.yaml: peer_protocols).
  # TCP only unless the environment needs more, e.g. [tcp, udp, icmp] for syslog.
  vpn_peer_protocols = try(local.vpn.peer_protocols, ["tcp"])

  computed_subnets = {
    for name, net in local.subnets : name => {
      cidr       = cidrsubnet(var.vpc_cidr, net.newbits, net.netnum)
      gateway_ip = cidrhost(cidrsubnet(var.vpc_cidr, net.newbits, net.netnum), 1)
      is_private = net.is_private
    }
  }

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "network"
    Team        = "platform-infrastructure"
  }
}
