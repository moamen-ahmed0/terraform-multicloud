# ------------------------------------------------------------------
# Production: every module from ../../modules, wired together
# What differs between environments lives in terraform.tfvars and config/.
# ------------------------------------------------------------------

locals {
  config = "${path.module}/config"

  # Same naming as the modules; the network needs the EKS cluster name for subnet tags
  base_name = join("-", compact([var.name_prefix, var.environment]))
}

# ------------------------------------------------------------------
# Network: VPC, subnets, NAT, route tables, S3 endpoint (config/subnets.yaml)
# ------------------------------------------------------------------
module "network" {
  source = "../../modules/network"

  environment            = var.environment
  name_prefix            = var.name_prefix
  vpc_cidr               = var.vpc_cidr
  subnets_file           = "${local.config}/subnets.yaml"
  eks_cluster_name       = "${local.base_name}-eks"
  create_s3_vpc_endpoint = true
}

# ------------------------------------------------------------------
# IAM: groups, users, roles, policies (config/iam.yaml)
# ------------------------------------------------------------------
module "iam" {
  source = "../../modules/iam"

  environment = var.environment
  name_prefix = var.name_prefix
  iam_file    = "${local.config}/iam.yaml"
}

# ------------------------------------------------------------------
# S3 buckets (config/buckets.yaml)
# ------------------------------------------------------------------
module "s3" {
  source = "../../modules/s3"

  environment  = var.environment
  name_prefix  = var.name_prefix
  buckets_file = "${local.config}/buckets.yaml"
}

# ------------------------------------------------------------------
# Databases: RDS (config/databases.yaml)
# ------------------------------------------------------------------
module "database" {
  source = "../../modules/database"

  environment         = var.environment
  name_prefix         = var.name_prefix
  vpc_id              = module.network.vpc_id
  subnet_ids          = module.network.subnet_ids
  rds_config_file     = "${local.config}/databases.yaml"
  allowed_cidr_blocks = [var.vpc_cidr]
}

# ------------------------------------------------------------------
# Kubernetes: EKS cluster and node groups (config/node_groups.yaml)
# ------------------------------------------------------------------
module "eks" {
  source = "../../modules/eks"

  environment            = var.environment
  name_prefix            = var.name_prefix
  vpc_id                 = module.network.vpc_id
  subnet_ids             = module.network.subnet_ids
  node_groups_file       = "${local.config}/node_groups.yaml"
  endpoint_public_access = var.eks_endpoint_public_access
}

# ------------------------------------------------------------------
# Messaging: SNS topic with SQS queues
# ------------------------------------------------------------------
module "events" {
  source = "../../modules/sns-sqs"

  name        = "events"
  environment = var.environment
  name_prefix = var.name_prefix
}

# ------------------------------------------------------------------
# Private access: Cloudflare Tunnel VM
# ------------------------------------------------------------------
module "cloudflare_tunnel" {
  source = "../../modules/cloudflareTunnel"

  environment = var.environment
  name_prefix = var.name_prefix
  vpc_id      = module.network.vpc_id
  subnet_id   = module.network.subnet_ids["cloudflare-subnet"][0]
}
