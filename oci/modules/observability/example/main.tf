# ------------------------------------------------------------------
# Observability example: example usage
# ------------------------------------------------------------------

# ==================================================================
# Terraform & Provider Configuration
# ==================================================================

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
# Observability Module
# ==================================================================

module "observability" {
  source = "../"

  region         = var.region
  environment    = var.environment
  compartment_id = var.compartment_id
}
