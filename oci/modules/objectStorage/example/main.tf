# ------------------------------------------------------------------
# Object Storage example: example usage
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
# Vault Module
# ==================================================================

module "vault" {
  source = "../../vault"

  environment    = var.environment
  compartment_id = var.compartment_id

  workload_keys = []
}

# ==================================================================
# Object Storage Module
# ==================================================================

module "object_storage" {
  source = "../"

  environment               = var.environment
  compartment_id            = var.compartment_id
  region                    = var.region
  vault_management_endpoint = module.vault.vault_management_endpoint
  buckets_file              = "${path.module}/buckets.yaml"
}
