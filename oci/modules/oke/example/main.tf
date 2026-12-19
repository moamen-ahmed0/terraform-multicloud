# ------------------------------------------------------------------
# OKE example: example usage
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

# Default provider: targets the working region where the cluster, node pools
# and networking are created.
provider "oci" {
  config_file_profile = var.profile
  region              = var.region
}

# Home-region provider: OKE creates its IAM resources (policies, dynamic
# groups) in the tenancy's home region, so the module requires a second,
# "home"-aliased provider in addition to the default one.
provider "oci" {
  alias = "home"
}

# ==================================================================
# Network Module
# ==================================================================

module "network" {
  source = "../../network"

  # General Configuration
  environment    = var.environment
  compartment_id = var.compartment_id

  # Networking
  vcn_cidrs    = var.vcn_cidrs
  subnets_file = "${path.module}/../../network/example/subnets.yaml"
}

# ==================================================================
# Vault Module
# ==================================================================

module "vault" {
  source = "../../vault"

  environment    = var.environment
  compartment_id = var.compartment_id

  workload_keys = [
    "oke-secrets-key",
  ]
}

# ==================================================================
# OKE Module
# ==================================================================

module "oke" {
  source = "../"

  # The module declares `configuration_aliases = [oci.home]`, so the caller
  # must explicitly pass both providers (once one is passed, the default is
  # no longer inherited automatically).
  #   oci      -> working region (cluster, nodes, VCN)
  #   oci.home -> tenancy home region (IAM policies/groups)
  providers = {
    oci      = oci
    oci.home = oci.home
  }

  # General Configuration
  environment    = var.environment
  region         = var.region
  compartment_id = var.compartment_id

  # Networking
  vcn_id     = module.network.vcn_id
  vcn_cidrs  = var.vcn_cidrs
  subnet_ids = module.network.subnet_ids

  # KMS / Vault
  vault_management_endpoint = module.vault.vault_management_endpoint
  vault_id                  = module.vault.vault_id

  # Kubernetes / OKE
  kubernetes_version  = var.kubernetes_version
  addon_versions      = var.addon_versions
  boot_volume_size_gb = var.boot_volume_size_gb
  node_pools_file     = "${path.module}/node_pools.yaml"

  scheduled_scaling = {
    enabled         = var.node_pool_scaler_image != null
    image           = var.node_pool_scaler_image
    node_pools      = null         # every pool sleeps; scope to one, e.g. ["workload"]
    scale_down_cron = "0 17 * * *" # UTC — 20:00 Cairo on summer time (UTC+3)
    scale_up_cron   = "0 5 * * *"  # UTC — 08:00 Cairo on summer time (UTC+3)
  }
}
