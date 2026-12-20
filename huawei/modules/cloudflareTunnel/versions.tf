# ------------------------------------------------------------------
# Cloudflare Tunnel module: Terraform and provider versions
# ------------------------------------------------------------------
terraform {
  required_version = ">= 1.17.3"

  required_providers {
    huaweicloud = {
      source  = "huaweicloud/huaweicloud"
      version = ">= 1.101.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.4.2"
    }
  }
}
