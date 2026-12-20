# ------------------------------------------------------------------
# Network module: Terraform and provider versions
# ------------------------------------------------------------------
terraform {
  required_version = ">= 1.17.3"

  required_providers {
    huaweicloud = {
      source  = "huaweicloud/huaweicloud"
      version = ">= 1.101.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.9.1, < 4.0.0"
    }
  }
}
