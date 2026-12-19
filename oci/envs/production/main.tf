# ------------------------------------------------------------------
# Production: every module from ../../modules, wired together
# What differs between environments lives in terraform.tfvars and config/.
# ------------------------------------------------------------------

locals {
  config = "${path.module}/config"
}

# ------------------------------------------------------------------
# Security: KMS vault and keys (used by every module below)
# ------------------------------------------------------------------
module "vault" {
  source = "../../modules/vault"

  environment      = var.environment
  name_prefix      = var.name_prefix
  compartment_id   = var.compartment_id
  workload_keys    = ["oke-secrets-key"]
  use_defined_tags = var.use_defined_tags
  tag_namespace    = var.tag_namespace
}

# ------------------------------------------------------------------
# Network: VCN, subnets, gateways, route tables
# ------------------------------------------------------------------
module "network" {
  source = "../../modules/network"

  environment      = var.environment
  name_prefix      = var.name_prefix
  compartment_id   = var.compartment_id
  vcn_cidrs        = var.vcn_cidrs
  subnets_file     = "${local.config}/subnets.yaml"
  use_defined_tags = var.use_defined_tags
  tag_namespace    = var.tag_namespace
}

# ------------------------------------------------------------------
# IAM: groups, users, policies (config/iam.yaml)
# ------------------------------------------------------------------
module "iam" {
  source = "../../modules/iam"

  environment               = var.environment
  name_prefix               = var.name_prefix
  compartment_id            = var.compartment_id
  iam_file                  = "${local.config}/iam.yaml"
  region                    = var.region
  vault_id                  = module.vault.vault_id
  vault_management_endpoint = module.vault.vault_management_endpoint
  use_defined_tags          = var.use_defined_tags
  tag_namespace             = var.tag_namespace
}

# ------------------------------------------------------------------
# DNS zones and records (config/zones.yaml)
# ------------------------------------------------------------------
module "dns" {
  source = "../../modules/dns"

  environment      = var.environment
  name_prefix      = var.name_prefix
  compartment_id   = var.compartment_id
  zones_file       = "${local.config}/zones.yaml"
  use_defined_tags = var.use_defined_tags
  tag_namespace    = var.tag_namespace
}

# ------------------------------------------------------------------
# Object Storage buckets (config/buckets.yaml)
# ------------------------------------------------------------------
module "object_storage" {
  source = "../../modules/objectStorage"

  environment               = var.environment
  compartment_id            = var.compartment_id
  region                    = var.region
  vault_management_endpoint = module.vault.vault_management_endpoint
  buckets_file              = "${local.config}/buckets.yaml"
  use_defined_tags          = var.use_defined_tags
  tag_namespace             = var.tag_namespace
}

# ------------------------------------------------------------------
# Databases: MySQL / PostgreSQL (config/database.yaml)
# ------------------------------------------------------------------
module "database" {
  source = "../../modules/database"

  environment               = var.environment
  name_prefix               = var.name_prefix
  region                    = var.region
  compartment_id            = var.compartment_id
  database_config_file      = "${local.config}/database.yaml"
  vault_id                  = module.vault.vault_id
  vault_management_endpoint = module.vault.vault_management_endpoint
  vcn_id                    = module.network.vcn_id
  vcn_cidr                  = var.vcn_cidrs[0]
  subnet_ids                = module.network.subnet_ids
  use_defined_tags          = var.use_defined_tags
  tag_namespace             = var.tag_namespace
}

# ------------------------------------------------------------------
# Kubernetes: OKE cluster and node pools (config/node_pools.yaml)
# ------------------------------------------------------------------
module "oke" {
  source = "../../modules/oke"

  providers = {
    oci      = oci
    oci.home = oci.home
  }

  environment               = var.environment
  name_prefix               = var.name_prefix
  region                    = var.region
  compartment_id            = var.compartment_id
  vcn_id                    = module.network.vcn_id
  vcn_cidrs                 = var.vcn_cidrs
  subnet_ids                = module.network.subnet_ids
  vault_id                  = module.vault.vault_id
  vault_management_endpoint = module.vault.vault_management_endpoint
  kubernetes_version        = var.kubernetes_version
  addon_versions            = var.addon_versions
  boot_volume_size_gb       = var.boot_volume_size_gb
  node_pools_file           = "${local.config}/node_pools.yaml"
  use_defined_tags          = var.use_defined_tags
  tag_namespace             = var.tag_namespace

  scheduled_scaling = {
    enabled = var.node_pool_scaler_image != null
    image   = var.node_pool_scaler_image
  }
}

# ------------------------------------------------------------------
# Private access: Cloudflare Tunnel VM
# ------------------------------------------------------------------
module "cloudflare_tunnel" {
  source = "../../modules/cloudflareTunnel"

  environment               = var.environment
  name_prefix               = var.name_prefix
  compartment_id            = var.compartment_id
  vcn_id                    = module.network.vcn_id
  subnet_id                 = module.network.subnet_ids["cloudflare-subnet"]
  ssh_cidrs                 = var.vcn_cidrs
  vault_id                  = module.vault.vault_id
  vault_management_endpoint = module.vault.vault_management_endpoint
  use_defined_tags          = var.use_defined_tags
  tag_namespace             = var.tag_namespace
}

# ------------------------------------------------------------------
# Observability: buckets, IAM user and secrets for the monitoring stack
# ------------------------------------------------------------------
module "observability" {
  source = "../../modules/observability"

  environment      = var.environment
  name_prefix      = var.name_prefix
  region           = var.region
  compartment_id   = var.compartment_id
  use_defined_tags = var.use_defined_tags
  tag_namespace    = var.tag_namespace

  # it looks up the vault by name, so the vault must exist first
  depends_on = [module.vault]
}
