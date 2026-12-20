# ------------------------------------------------------------------
# Network / Subnets module: resources
# ------------------------------------------------------------------

# ==================================================================
# Data Sources
# ==================================================================

data "aws_availability_zones" "available" {
  state = "available"
}

# ==================================================================
# Subnets
# ==================================================================

locals {
  # Spread each network's subnets over the region's availability zones by index.
  subnet_az = {
    for k, v in var.subnets : k => element(data.aws_availability_zones.available.names, v.index % length(data.aws_availability_zones.available.names))
  }
}

#tfsec:ignore:aws-ec2-no-public-ip-subnet
resource "aws_subnet" "this" {
  for_each = var.subnets

  vpc_id                  = var.vpc_id
  cidr_block              = each.value.cidr_block
  availability_zone       = local.subnet_az[each.key]
  map_public_ip_on_launch = each.value.is_public

  tags = merge(
    {
      Name        = "${local.base_name}-${each.value.network}-${each.value.index}"
      Environment = var.environment
      Network     = each.value.network
    },
    each.value.extra_tags,
  )
}
