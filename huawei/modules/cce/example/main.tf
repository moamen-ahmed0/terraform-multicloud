# ------------------------------------------------------------------
# CCE example: example usage
# ------------------------------------------------------------------

# ==================================================================
# Terraform & Provider Configuration
# ==================================================================
terraform {
  required_version = ">= 1.17.3"

  required_providers {
    huaweicloud = {
      source  = "huaweicloud/huaweicloud"
      version = "1.101.0"
    }
  }
}

provider "huaweicloud" {
  region = var.region
}

# ==================================================================
# Network Module
# ==================================================================
module "network" {
  source       = "../../network"
  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
  subnets_file = "${path.module}/../../network/example/subnets.yaml"
  vpn_file     = "${path.module}/../../network/example/vpn.yaml"
}

# ==================================================================
# Database Module
# ==================================================================
module "database" {
  source              = "../../database"
  region              = var.region
  vpc_id              = module.network.vpc_id
  subnet_ids          = module.network.subnet_ids
  environment         = var.environment
  rds_config_file     = "${path.module}/../../database/example/rds.yaml"
  allowed_cidr_blocks = [var.vpc_cidr]
}

# ==================================================================
# EVS KMS Agency
# ==================================================================
resource "huaweicloud_identity_agency" "evs_access_kms" {
  name                   = "EVSAccessKMS"
  description            = "Allows EVS to use KMS keys for encrypted CCE and connector disks"
  delegated_service_name = "op_svc_evs"

  project_role {
    project = var.region
    roles   = ["KMS Administrator"]
  }
}

# ==================================================================
# CCE Module
# ==================================================================
module "cce_cluster" {
  source            = "../"
  region            = var.region
  environment       = var.environment
  vpc_id            = module.network.vpc_id
  subnet_ids        = module.network.subnet_ids
  subnet_cidrs      = module.network.subnet_cidrs
  cce_yaml_path     = "${path.module}/node_pools.yaml"
  evs_kms_agency_id = huaweicloud_identity_agency.evs_access_kms.id
}

# ==================================================================
# OBS Module
# ==================================================================
module "obs" {
  source       = "../../obs"
  environment  = var.environment
  region       = var.region
  buckets_yaml = "${path.module}/../../obs/example/buckets.yaml"
}


module "dns" {
  source      = "../../dns"
  environment = var.environment
  region      = var.region
  vpc_id      = module.network.vpc_id
  zones_file  = "${path.module}/../../dns/example/zones.yaml"

  depends_on = [module.network]
}


module "cloudflare_tunnel" {
  source = "../../cloudflareTunnel"

  environment       = var.environment
  region            = var.region
  vpc_id            = module.network.vpc_id
  subnet_id         = module.network.subnet_ids["cloudflare-subnet"]
  ssh_cidrs         = [var.vpc_cidr]
  evs_kms_agency_id = huaweicloud_identity_agency.evs_access_kms.id
  depends_on        = [module.network]
}

