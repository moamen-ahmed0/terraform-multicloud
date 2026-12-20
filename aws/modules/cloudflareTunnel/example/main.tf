# ------------------------------------------------------------------
# Cloudflare Tunnel example: example usage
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

module "cloudflare_tunnel" {
  source = "../"

  environment = var.environment
  vpc_id      = module.network.vpc_id
  subnet_id   = module.network.subnet_ids["cloudflare-subnet"][0]

  # Test setup: let the secret name be reused right after a destroy
  secret_recovery_window_days = 0
}
