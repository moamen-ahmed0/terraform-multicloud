# ------------------------------------------------------------------
# Network example: example usage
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
  source = "../"

  environment            = var.environment
  vpc_cidr               = var.vpc_cidr
  subnets_file           = "${path.module}/subnets.yaml"
  create_s3_vpc_endpoint = true
}
