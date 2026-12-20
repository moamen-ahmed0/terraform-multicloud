# ------------------------------------------------------------------
# Network module: resources
# ------------------------------------------------------------------

# ==================================================================
# VPC
# ==================================================================
module "vpc" {
  source      = "./modules/vpc"
  environment = var.environment
  name_prefix = var.name_prefix
  vpc_cidr    = var.vpc_cidr
  common_tags = local.common_tags
}

# ==================================================================
# Subnets
# ==================================================================
module "subnets" {
  source      = "./modules/subnets"
  environment = var.environment
  name_prefix = var.name_prefix
  vpc_id      = module.vpc.vpc_id
  vpc_cidr    = var.vpc_cidr
  subnets     = local.computed_subnets
  common_tags = local.common_tags

  # Without this the private ACL drops everything arriving over the VPN.
  vpn_peer_cidrs     = local.vpn_peer_cidrs
  vpn_peer_protocols = local.vpn_peer_protocols
}

# ==================================================================
# NAT Gateway
# ==================================================================
module "nat" {
  source      = "./modules/nat"
  name        = "${local.base_name}-nat"
  environment = var.environment
  name_prefix = var.name_prefix
  vpc_id      = module.vpc.vpc_id
  common_tags = local.common_tags
  subnet_name = var.subnet_names.nat

  subnet_ids = {
    for name, cfg in local.computed_subnets :
    name => module.subnets.subnet_ids[name]
    if cfg.is_private
  }

  snat_subnet_ids = {
    for name, cfg in local.computed_subnets :
    name => module.subnets.subnet_ids[name]
    if cfg.is_private
  }
}

# ==================================================================
# VPC Endpoints
# ==================================================================
module "vpcep" {
  source      = "./modules/vpcep"
  vpc_id      = module.vpc.vpc_id
  subnet_ids  = module.subnets.subnet_ids
  environment = var.environment
  name_prefix = var.name_prefix

  subnet_name            = var.subnet_names.vpc_endpoints
  obs_gateway_service_id = var.obs_gateway_service_id
}

# ==================================================================
# VPN - site-to-site IPsec
# ==================================================================
resource "random_password" "vpn_psk" {
  for_each = {
    for key in keys(local.vpn.connections) : key => key
    if !contains(nonsensitive(keys(var.vpn_shared_secrets)), key)
  }

  length  = 32
  special = false
}

# Store automatically generated VPN PSKs in CSMS so they can be retrieved by
# authorized users in the Huawei Cloud console. User-supplied PSKs remain
# caller-managed and are not copied into CSMS by this module .
resource "huaweicloud_csms_secret" "vpn_generated_psks" {
  count = length(random_password.vpn_psk) > 0 ? 1 : 0

  name        = "${lower(local.base_name)}-vpn-${local.vpn.name}-psks"
  description = "Automatically generated PSKs for the ${var.environment} ${local.vpn.name} VPN"
  secret_text = jsonencode({ for key, pw in random_password.vpn_psk : key => pw.result })
  tags        = local.common_tags
}

module "vpn" {
  source      = "./modules/vpn"
  environment = var.environment
  name_prefix = var.name_prefix
  name        = local.vpn.name
  common_tags = local.common_tags
  vpc_id      = module.vpc.vpc_id

  availability_zones = var.vpn_availability_zones
  connect_subnet_id  = lookup(module.subnets.subnet_ids, local.vpn.connect_subnet_name, null)
  local_subnets      = [var.vpc_cidr]

  connections = local.vpn.connections

  # Mbit/s per gateway EIP; 10 if vpn.yaml doesn't set it
  bandwidth_size = try(local.vpn.bandwidth_size, 10)

  shared_secrets = merge(
    var.vpn_shared_secrets,
    { for key, pw in random_password.vpn_psk : key => pw.result }
  )
}
