# ------------------------------------------------------------------
# Network / Subnets module: Terraform and provider versions
# ------------------------------------------------------------------
terraform {
  required_providers {
    huaweicloud = {
      source  = "huaweicloud/huaweicloud"
      version = ">= 1.101.0"
    }
  }
}
