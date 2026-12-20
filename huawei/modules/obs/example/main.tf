# ------------------------------------------------------------------
# OBS example: example usage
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
# OBS Module
# ==================================================================
module "obs" {
  source       = "../"
  environment  = var.environment
  region       = var.region
  buckets_yaml = "${path.module}/buckets.yaml"
}
