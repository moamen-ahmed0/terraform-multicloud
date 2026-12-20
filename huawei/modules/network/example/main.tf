# ------------------------------------------------------------------
# Network example: example usage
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
  region  = var.region
  profile = "DEFAULT"
}

# ==================================================================
# Network Module
# ==================================================================
module "network" {
  source             = "../"
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  subnets_file       = "${path.module}/subnets.yaml"
  vpn_file           = "${path.module}/vpn.yaml"
  vpn_shared_secrets = var.vpn_shared_secrets
}
