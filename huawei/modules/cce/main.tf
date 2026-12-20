# ------------------------------------------------------------------
# CCE module: resources
# ------------------------------------------------------------------

# ==================================================================
# Keypair — shared by every node pool
# ==================================================================
resource "tls_private_key" "cce" {
  algorithm = "ED25519"
}

resource "huaweicloud_compute_keypair" "cce" {
  name       = "${local.base_name}-cce-key"
  public_key = tls_private_key.cce.public_key_openssh
}

resource "huaweicloud_csms_secret" "cce_keypair" {
  name        = "${local.base_name}-cce-private-key"
  description = "Shared private SSH key pair for all ${var.environment} CCE node pools"

  secret_text = tls_private_key.cce.private_key_openssh

  tags = local.common_tags
}

resource "huaweicloud_kms_key" "node_pool_disks" {
  key_alias        = "${local.base_name}-cce-node-pool-disks"
  key_description  = "Encrypts CCE node-pool disks"
  key_usage        = "ENCRYPT_DECRYPT"
  pending_days     = "7"
  rotation_enabled = true

  tags = local.common_tags
}

# KMS key material cannot leave KMS. This secret records its ID for
# administrator discovery and can itself be encrypted by the same CMK.
resource "huaweicloud_csms_secret" "node_pool_disks_kms_key_id" {
  name        = "${local.base_name}-cce-node-pool-disks-kms-key-id"
  description = "KMS key ID used to encrypt CCE node-pool disks"
  kms_key_id  = huaweicloud_kms_key.node_pool_disks.key_id
  secret_text = huaweicloud_kms_key.node_pool_disks.key_id

  tags = local.common_tags
}

# ==================================================================
# CCE Cluster
# ==================================================================
module "cce" {
  source                 = "./modules/cce"
  environment            = var.environment
  name_prefix            = var.name_prefix
  vpc_id                 = var.vpc_id
  subnet_ids             = var.subnet_ids
  subnet_names           = var.subnet_names
  subnet_cidrs           = var.subnet_cidrs
  enable_public_endpoint = var.enable_public_endpoint
  common_tags            = local.common_tags
}

# ==================================================================
# Node Pools — one resource per YAML entry
# ==================================================================
module "node_pool" {
  source            = "./modules/node_pool"
  node_pools        = local.node_pools
  cluster_id        = module.cce.cluster_id
  key_pair          = huaweicloud_compute_keypair.cce.name
  kms_key_id        = huaweicloud_kms_key.node_pool_disks.key_id
  evs_kms_agency_id = var.evs_kms_agency_id
  common_tags       = local.common_tags
  node_image_id     = var.node_image_id
}

# ==================================================================
# Addons
# ==================================================================
module "addons" {
  source     = "./modules/addons"
  cluster_id = module.cce.cluster_id
  region     = var.region
  depends_on = [module.node_pool]
}

# ==================================================================
# Pod Identity — an agency per service account, and the link between them
# ==================================================================
# Pods that run as the service account can call Huawei Cloud with the agency's roles, using
# temporary keys from CCE (no access key or secret key in the pod). Other pods and the node don't
# get these rights.
resource "huaweicloud_identity_agency" "pod_identity" {
  for_each = var.pod_identities

  name                   = "${local.base_name}-${each.key}-pods"
  description            = "Pod Identity: pods running as ${each.value.namespace}/${each.value.service_account} in the ${var.environment} CCE cluster"
  delegated_service_name = "op_svc_cce"
  duration               = "FOREVER"

  project_role {
    project = var.region
    roles   = each.value.roles
  }
}

resource "huaweicloud_cce_cluster_pod_identity_association" "this" {
  for_each = var.pod_identities

  cluster_id      = module.cce.cluster_id
  namespace       = each.value.namespace
  service_account = each.value.service_account
  agency_name     = huaweicloud_identity_agency.pod_identity[each.key].name
}
