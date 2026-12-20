# ------------------------------------------------------------------
# Global: Terraform version, provider versions and providers
# ------------------------------------------------------------------

terraform {
  required_version = "1.17.3"

  required_providers {
    huaweicloud = {
      source  = "huaweicloud/huaweicloud"
      version = "1.101.0"
    }
  }
}

# Credentials come from the environment: HW_ACCESS_KEY and HW_SECRET_KEY.
provider "huaweicloud" {
  region = var.region
}
