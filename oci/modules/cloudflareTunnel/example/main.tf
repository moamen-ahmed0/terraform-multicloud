# ------------------------------------------------------------------
# Cloudflare Tunnel example: example usage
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
# Network Module (existing VCN + subnets)
# ==================================================================

module "network" {
  source = "../../network"

  environment    = var.environment
  compartment_id = var.compartment_id
  vcn_cidrs      = var.vcn_cidrs
  subnets_file   = "${path.module}/../../network/example/subnets.yaml"
}

# ==================================================================
# vault Module
# ==================================================================

module "vault" {
  source = "../../vault"

  environment    = var.environment
  compartment_id = var.compartment_id
}

# ==================================================================
# Cloudflare Tunnel Module
# ==================================================================
# The module generates the SSH keypair, installs the public key on the
# instance, and stores the private key as a Vault secret named
# "<environment>-tunnel-ssh-key" (e.g. staging-tunnel-ssh-key; see the
# `ssh_secret_name` output). Teammates fetch it to SSH in:
#   oci secrets secret-bundle get-secret-bundle-by-name \
#     --secret-name <environment>-tunnel-ssh-key \
#     --vault-id <vault-ocid> \
#     --query 'data."secret-bundle-content".content' --raw-output \
#     | base64 --decode > ~/.ssh/<environment>-tunnel-ssh-key
#   chmod 600 ~/.ssh/<environment>-tunnel-ssh-key

module "cloudflare_tunnel" {
  source = "../"

  environment    = var.environment
  compartment_id = var.compartment_id

  # Networking
  vcn_id    = module.network.vcn_id
  subnet_id = module.network.subnet_ids["cloudflare-subnet"]

  # Inbound SSH only from inside the VCN
  ssh_cidrs = var.vcn_cidrs

  # KMS / Vault
  vault_id                  = module.vault.vault_id
  vault_management_endpoint = module.vault.vault_management_endpoint
}
