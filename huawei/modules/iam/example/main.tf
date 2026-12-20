# ------------------------------------------------------------------
# IAM example: example usage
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
  # shared_config_file = pathexpand("~/.hcloud/config.json")
}

# ==================================================================
# IAM Module
# ==================================================================
module "iam" {
  source = "../"

  environment = var.environment
  region      = var.region
  iam_file    = "${path.module}/iam.yaml"
  policy_dir  = "${path.module}/policies"
}
