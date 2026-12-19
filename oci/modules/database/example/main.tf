# ------------------------------------------------------------------
# Database example: example usage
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
# Network Module
# ==================================================================

module "network" {
  source = "../../network"

  compartment_id = var.compartment_id
  environment    = var.environment
  vcn_cidrs      = var.vcn_cidrs
  subnets_file   = "${path.module}/../../network/example/subnets.yaml"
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
# Database Module
# ==================================================================

module "database" {
  source = "../"

  database_config_file      = "${path.module}/database.yaml"
  environment               = var.environment
  region                    = var.region
  compartment_id            = var.compartment_id
  vault_management_endpoint = module.vault.vault_management_endpoint
  vault_id                  = module.vault.vault_id
  subnet_ids                = module.network.subnet_ids
  vcn_id                    = module.network.vcn_id
  vcn_cidr                  = var.vcn_cidrs[0]
}
