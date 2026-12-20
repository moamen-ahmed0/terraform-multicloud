# ------------------------------------------------------------------
# CCE / CCE module: resources
# ------------------------------------------------------------------

# ==================================================================
# Data Sources
# ==================================================================
data "huaweicloud_vpc_subnet" "eni" {
  id = var.subnet_ids[var.subnet_names.pods]
}

# ==================================================================
# EIP for public endpoint
# ==================================================================
resource "huaweicloud_vpc_eip" "apiserver" {
  count = var.enable_public_endpoint ? 1 : 0

  publicip {
    type = "5_bgp" # 5_bgp dynamic BGP / 5_sbgp static BGP
  }

  bandwidth {
    name        = "${local.base_name}-cce-apiserver-eip-bw"
    size        = 5         # Mbit/s, 1-300
    share_type  = "PER"     # PER this IP only / WHOLE shared pool
    charge_mode = "traffic" # traffic pay per GB / bandwidth pay for the size
  }

  tags = merge(
    var.common_tags,
    { Name = "${local.base_name}-cce-apiserver-eip" },
  )
}

# ==================================================================
# Child CCE Module — Cluster Resource
# ==================================================================
resource "huaweicloud_cce_cluster" "this" {
  name                   = "${local.base_name}-cce"
  flavor_id              = "cce.s1.small"
  cluster_type           = "VirtualMachine"
  cluster_version        = var.cluster_version
  multi_az               = false
  vpc_id                 = var.vpc_id
  subnet_id              = var.subnet_ids[var.subnet_names.cp]
  eni_subnet_id          = data.huaweicloud_vpc_subnet.eni.ipv4_subnet_id # no eni_subnet_cidr: the API never returns it, so every plan showed a change
  eip                    = var.enable_public_endpoint ? huaweicloud_vpc_eip.apiserver[0].address : null
  container_network_type = "eni"
  service_network_cidr   = "10.247.0.0/16" # ClusterIPs
  kube_proxy_mode        = "ipvs"
  authentication_mode    = "rbac"

  tags = merge(
    var.common_tags,
    { Name = "${local.base_name}-cce-cluster" },
  )

  # ==================================================================
  # Deletion behaviour
  # ==================================================================

  # false = don't take PVC storage with a destroy.
  delete_evs = "false"
  delete_obs = "false"
  delete_sfs = "false"
  delete_efs = "false"
  delete_net = "false"
}


# ==================================================================
# API Server Ingress
# ==================================================================
# searching for the security groups for the cce and add the rule to it

data "huaweicloud_networking_secgroups" "all" {
  depends_on = [huaweicloud_cce_cluster.this]
}

locals {
  control_plane_security_group_name_prefix = "${huaweicloud_cce_cluster.this.name}-cce-control-"

  control_plane_security_group_id = try(
    [for sg in data.huaweicloud_networking_secgroups.all.security_groups :
      sg.id if startswith(sg.name, local.control_plane_security_group_name_prefix)
    ][0],
    null
  )
}

# Default control-plane SG is VPC-only; without this the EIP is unreachable.
resource "huaweicloud_networking_secgroup_rule" "apiserver_from_internet" {
  count = var.enable_public_endpoint ? 1 : 0

  security_group_id = local.control_plane_security_group_id
  description       = "kube-apiserver access from internet"
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 5443
  port_range_max    = 5443
  remote_ip_prefix  = "0.0.0.0/0"
}
