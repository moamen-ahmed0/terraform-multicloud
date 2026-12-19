# ------------------------------------------------------------------
# Production: Terraform version, provider versions and providers
# ------------------------------------------------------------------

terraform {
  required_version = "1.17.3"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "10.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
    time = {
      source  = "hashicorp/time"
      version = "0.14.2"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "4.4.2"
    }
  }
}

provider "oci" {
  config_file_profile = var.profile
  region              = var.region
}

# IAM resources (OKE dynamic groups and policies) are created in the home region.
provider "oci" {
  alias               = "home"
  config_file_profile = var.profile
  region              = var.home_region
}
