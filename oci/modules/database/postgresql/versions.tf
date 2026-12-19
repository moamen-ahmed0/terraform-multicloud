# ------------------------------------------------------------------
# Database / PostgreSQL module: Terraform and provider versions
# ------------------------------------------------------------------

terraform {
  required_version = ">= 1.17.3"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 10.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.9.1"
    }
  }
}
