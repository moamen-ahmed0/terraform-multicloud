# ------------------------------------------------------------------
# Network module: resources
# ------------------------------------------------------------------

# ==================================================================
# VPC
# ==================================================================

module "vpc" {
  source = "./modules/vpc"

  environment = var.environment

  name_prefix = var.name_prefix
  scope       = local.scope
  vpc_cidr    = var.vpc_cidr
}

# ==================================================================
# Flow Logs
# ==================================================================

module "flow_logs" {
  source = "./modules/flow-logs"

  environment = var.environment

  name_prefix = var.name_prefix
  scope       = local.scope
  vpc_id      = module.vpc.vpc_id
}

# ==================================================================
# Subnets
# ==================================================================

module "subnets" {
  source = "./modules/subnets"

  environment = var.environment

  name_prefix = var.name_prefix
  vpc_id      = module.vpc.vpc_id

  subnets = {
    for k, v in local.computed_subnets : k => {
      cidr_block = v.cidr_block
      network    = v.network
      index      = v.index
      is_public  = v.is_public
      extra_tags = v.extra_tags
    }
  }
}

# ==================================================================
# NAT Gateway (in the first public subnet)
# ==================================================================

module "nat" {
  source = "./modules/nat"

  environment = var.environment

  name_prefix      = var.name_prefix
  scope            = local.scope
  public_subnet_id = module.subnets.subnet_ids["${var.subnet_names.public}-0"]
}

# ==================================================================
# Route Tables (+ subnet associations)
# ==================================================================

module "route_tables" {
  source = "./modules/route-tables"

  environment = var.environment

  name_prefix = var.name_prefix
  scope       = local.scope
  vpc_id      = module.vpc.vpc_id

  # Subnet key -> route table name, from the associations in the subnets file.
  subnet_ids = module.subnets.subnet_ids
  associations = {
    for k, v in local.computed_subnets : k => v.route_table_key
  }

  route_tables = {
    public = {
      routes = {
        internet = {
          destination_cidr_block = "0.0.0.0/0"
          gateway_id             = module.vpc.internet_gateway_id
        }
      }
    }
    private = {
      routes = {
        nat = {
          destination_cidr_block = "0.0.0.0/0"
          nat_gateway_id         = module.nat.nat_gateway_id
        }
      }
    }
    isolated = {
      routes = {} # no internet access
    }
  }
}

# ==================================================================
# VPN Subnets
# ==================================================================

module "vpn_subnets" {
  source = "./modules/vpn-subnets"

  environment = var.environment

  name_prefix    = var.name_prefix
  vpc_id         = module.vpc.vpc_id
  vpn_gateway_id = module.vpc.vpn_gateway_id
  nat_gw_id      = module.nat.nat_gateway_id
  subnets        = local.vpn_subnets
}

# ==================================================================
# S3 Gateway VPC Endpoint
# ==================================================================

data "aws_region" "current" {}

resource "aws_vpc_endpoint" "s3" {
  count             = var.create_s3_vpc_endpoint ? 1 : 0
  vpc_id            = module.vpc.vpc_id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids = concat(
    values(module.route_tables.route_table_ids),
    var.s3_endpoint_additional_route_table_ids,
  )

  tags = {
    Name        = "${local.base_name}-s3-gateway-endpoint"
    Environment = var.environment
    Scope       = local.scope
  }
}
