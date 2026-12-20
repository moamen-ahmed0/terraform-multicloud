# ------------------------------------------------------------------
# Database example: example usage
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
  source = "../"

  region = var.region

  # Network references from the Network module above
  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.subnet_ids # Map of subnet name → subnet ID

  environment = var.environment # Propagated to all resource name prefixes

  # Allow inbound DB connections from anywhere within the VPC
  allowed_cidr_blocks = [var.vpc_cidr]

  # Path to the YAML file that defines which RDS instances to create
  rds_config_file = "${path.module}/rds.yaml"
}
