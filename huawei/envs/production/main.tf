# ------------------------------------------------------------------
# Production: every module from ../../modules, wired together
# What differs between environments lives in terraform.tfvars and config/.
# ------------------------------------------------------------------

locals {
  config = "${path.module}/config"
}

# ------------------------------------------------------------------
# Network: VPC, subnets, NAT, VPC endpoints, VPN
# ------------------------------------------------------------------
module "network" {
  source = "../../modules/network"

  environment  = var.environment
  name_prefix  = var.name_prefix
  vpc_cidr     = var.vpc_cidr
  subnets_file = "${local.config}/subnets.yaml"
  vpn_file     = "${local.config}/vpn.yaml"
}

# ------------------------------------------------------------------
# IAM: groups, users, policies (config/iam.yaml)
# ------------------------------------------------------------------
module "iam" {
  source = "../../modules/iam"

  environment = var.environment
  name_prefix = var.name_prefix
  region      = var.region
  iam_file    = "${local.config}/iam.yaml"
  policy_dir  = "${local.config}/policies"
}

# ------------------------------------------------------------------
# DNS zones and records (config/zones.yaml)
# ------------------------------------------------------------------
module "dns" {
  source = "../../modules/dns"

  environment = var.environment
  name_prefix = var.name_prefix
  region      = var.region
  vpc_id      = module.network.vpc_id
  zones_file  = "${local.config}/zones.yaml"

  depends_on = [module.network]
}

# ------------------------------------------------------------------
# OBS buckets (config/buckets.yaml)
# ------------------------------------------------------------------
module "obs" {
  source = "../../modules/obs"

  environment  = var.environment
  region       = var.region
  buckets_yaml = "${local.config}/buckets.yaml"
}

# ------------------------------------------------------------------
# Databases: RDS (config/rds.yaml)
# ------------------------------------------------------------------
module "database" {
  source = "../../modules/database"

  environment         = var.environment
  name_prefix         = var.name_prefix
  region              = var.region
  vpc_id              = module.network.vpc_id
  subnet_ids          = module.network.subnet_ids
  rds_config_file     = "${local.config}/rds.yaml"
  allowed_cidr_blocks = [var.vpc_cidr]
}

# ------------------------------------------------------------------
# Kubernetes: CCE cluster and node pools (config/node_pools.yaml)
# ------------------------------------------------------------------
module "cce" {
  source = "../../modules/cce"

  environment       = var.environment
  name_prefix       = var.name_prefix
  region            = var.region
  vpc_id            = module.network.vpc_id
  subnet_ids        = module.network.subnet_ids
  subnet_cidrs      = module.network.subnet_cidrs
  cce_yaml_path     = "${local.config}/node_pools.yaml"
  evs_kms_agency_id = var.evs_kms_agency_id
}

# ------------------------------------------------------------------
# Private access: Cloudflare Tunnel VM
# ------------------------------------------------------------------
module "cloudflare_tunnel" {
  source = "../../modules/cloudflareTunnel"

  environment       = var.environment
  name_prefix       = var.name_prefix
  region            = var.region
  vpc_id            = module.network.vpc_id
  subnet_id         = module.network.subnet_ids["cloudflare-subnet"]
  ssh_cidrs         = [var.vpc_cidr]
  evs_kms_agency_id = var.evs_kms_agency_id

  depends_on = [module.network]
}
