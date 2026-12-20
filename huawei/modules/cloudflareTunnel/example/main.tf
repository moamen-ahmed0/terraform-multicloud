# ------------------------------------------------------------------
# Cloudflare Tunnel example: example usage
# ------------------------------------------------------------------

# ==================================================================
# Terraform & Provider Configuration
# ==================================================================
terraform {
  required_version = ">= 1.17.3"

  required_providers {
    huaweicloud = {
      source  = "huaweicloud/huaweicloud"
      version = "1.101.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.4"
    }
  }
}

provider "huaweicloud" {
  region = var.region

}

# ==================================================================
# Network Module
# ==================================================================
module "network" {
  source = "../../network"

  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
  subnets_file = "${path.module}/../../network/example/subnets.yaml"
  vpn_file     = "${path.module}/../../network/example/vpn.yaml"

}

# ==================================================================
# EVS KMS Agency
# ==================================================================
resource "huaweicloud_identity_agency" "evs_access_kms" {
  name                   = "EVSAccessKMS"
  description            = "Allows EVS to use KMS keys for encrypted CCE and connector disks"
  delegated_service_name = "op_svc_evs"

  project_role {
    project = var.region
    roles   = ["KMS Administrator"]
  }
}

# ==================================================================
# Cloudflare Tunnel Module
# ==================================================================
module "cloudflare_tunnel" {
  source = "../"

  environment       = var.environment
  region            = var.region
  vpc_id            = module.network.vpc_id
  subnet_id         = module.network.subnet_ids["cloudflare-subnet"]
  ssh_cidrs         = [var.vpc_cidr]
  evs_kms_agency_id = huaweicloud_identity_agency.evs_access_kms.id
  depends_on        = [module.network]
}
