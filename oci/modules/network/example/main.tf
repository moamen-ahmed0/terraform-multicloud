# ------------------------------------------------------------------
# Network example: example usage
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

module "network" {
  source = "../"

  compartment_id = var.compartment_id
  environment    = var.environment
  vcn_cidrs      = var.vcn_cidrs
  subnets_file   = "${path.module}/subnets.yaml"
  vpn_file       = var.vpn_file
  peerings       = var.peerings
}
