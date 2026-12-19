# ------------------------------------------------------------------
# IAM example: example usage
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

# Vault to hold the generated user credentials (auth tokens, API keys, etc.).
module "vault" {
  source = "../../vault"

  environment    = var.environment
  compartment_id = var.compartment_id
}

module "iam" {
  source = "../"

  environment    = var.environment
  compartment_id = var.compartment_id

  # Vault where generated user credentials are stored as secrets.
  vault_id                  = module.vault.vault_id
  vault_management_endpoint = module.vault.vault_management_endpoint

  # Groups, users, dynamic groups, and policies are defined in this YAML file.
  iam_file = "${path.module}/iam.yaml"
  region   = var.region
}
