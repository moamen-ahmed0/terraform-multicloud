# ------------------------------------------------------------------
# DNS example: example usage
# ------------------------------------------------------------------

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

module "network" {
  source       = "../../network"
  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
  subnets_file = "${path.module}/../../network/example/subnets.yaml"
  vpn_file     = "${path.module}/../../network/example/vpn.yaml"
}

module "dns" {
  source = "../"

  environment = var.environment
  region      = var.region
  vpc_id      = module.network.vpc_id
  zones_file  = "${path.module}/zones.yaml"

  depends_on = [module.network]
}
