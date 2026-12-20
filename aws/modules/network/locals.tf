# ------------------------------------------------------------------
# Network module: local values
# ------------------------------------------------------------------

locals {
  scope          = "main-vpc"
  subnets_config = yamldecode(file(var.subnets_file))

  networks = {
    for k, v in local.subnets_config.subnets : k => {
      newbits   = v.newbits
      netnums   = v.netnums
      is_public = try(v.is_public, false)
    }
  }

  # Flip associations: { <network> = <route table> }.
  network_route_table_map = merge([
    for rt_key, networks in local.subnets_config.associations : {
      for network in networks : network => rt_key
    }
  ]...)

  # Load balancer and EKS discovery tags, by subnet role.
  extra_tags = {
    for k in keys(local.networks) : k => merge(
      k == var.subnet_names.public ? { "kubernetes.io/role/elb" = "1" } : {},
      k == var.subnet_names.internal_lb ? { "kubernetes.io/role/internal-elb" = "1" } : {},
      var.eks_cluster_name != null && contains(var.subnet_names.eks_nodes, k) ? { "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared" } : {},
    )
  }

  # One subnet per netnum (= per availability zone), keyed "<network>-<index>".
  computed_subnets = merge([
    for net_key, net in local.networks : {
      for i, netnum in net.netnums : "${net_key}-${i}" => {
        network         = net_key
        index           = i
        cidr_block      = cidrsubnet(var.vpc_cidr, net.newbits, netnum)
        is_public       = net.is_public
        route_table_key = local.network_route_table_map[net_key]
        extra_tags      = local.extra_tags[net_key]
      }
    }
  ]...)

  # VPN subnets: one /28 and route table per peer, routing remote_cidr via the VPN gateway.
  vpn_subnets = {
    for k, v in try(local.subnets_config.vpn_subnets, {}) : k => {
      cidr_block  = cidrsubnet(var.vpc_cidr, v.newbits, v.netnum)
      remote_cidr = v.remote_cidr
    }
  }
}
