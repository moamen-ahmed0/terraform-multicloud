# ------------------------------------------------------------------
# Database example: example usage
# ------------------------------------------------------------------

terraform {
  required_version = "1.17.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  region  = var.region
  profile = var.profile
}

module "network" {
  source = "../../network"

  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
  subnets_file = "${path.module}/../../network/example/subnets.yaml"
}

# One RDS instance per top-level key in databases.yaml.
# Engines: mysql | postgres | sqlserver-ex
module "database" {
  source = "../"

  environment     = var.environment
  vpc_id          = module.network.vpc_id
  rds_config_file = "${path.module}/databases.yaml"

  # DB port ingress: VPC-internal only
  allowed_cidr_blocks = [var.vpc_cidr]

  # 0 so a destroy/re-apply can reuse the secret names. Use 30 in production.
  secret_recovery_window_in_days = 0

  # Each database's "subnet_ids" field picks a key from this map.
  subnet_ids = module.network.subnet_ids
}
