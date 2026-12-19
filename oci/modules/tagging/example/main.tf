# ------------------------------------------------------------------
# Tagging example: example usage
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

provider "oci" {
  config_file_profile = var.profile
  region              = var.region
}

# ==================================================================
# Tagging Module
# ==================================================================

module "tagging" {
  source = "../"

  # Namespace lives in the tenancy/root compartment so tags are usable everywhere.
  compartment_id = var.compartment_id
}
