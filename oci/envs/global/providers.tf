# ------------------------------------------------------------------
# Global: Terraform version, provider versions and providers
# ------------------------------------------------------------------

terraform {
  required_version = "1.17.3"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "10.0.0"
    }
  }
}

# Tag namespaces are IAM resources: they live in the home region.
provider "oci" {
  config_file_profile = var.profile
  region              = var.home_region
}
