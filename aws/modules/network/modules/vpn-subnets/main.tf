# ------------------------------------------------------------------
# Network / VPN Subnets module: resources
# ------------------------------------------------------------------

# ==================================================================
# VPN Partner Subnets
# ==================================================================

data "aws_availability_zones" "available" {
  state = "available"
}

# ==================================================================
# Subnets
# ==================================================================

resource "aws_subnet" "vpn_subnets" {
  for_each                = var.subnets
  vpc_id                  = var.vpc_id
  cidr_block              = each.value.cidr_block
  availability_zone       = element(data.aws_availability_zones.available.names, 0)
  map_public_ip_on_launch = false

  tags = {
    Name        = "${local.base_name}-${each.key}-vpn-subnet"
    Environment = var.environment
    Scope       = "${each.key}-vpn"
  }
}

# ==================================================================
# Route Tables
# ==================================================================

resource "aws_route_table" "tables" {
  for_each = var.subnets
  vpc_id   = var.vpc_id

  tags = {
    Name        = "${local.base_name}-${each.key}-vpn-route-table"
    Environment = var.environment
    Scope       = "${each.key}-vpn"
  }
}

# ==================================================================
# Routes
# ==================================================================

resource "aws_route" "vpn_routes" {
  for_each               = var.subnets
  route_table_id         = aws_route_table.tables[each.key].id
  destination_cidr_block = each.value.remote_cidr
  gateway_id             = var.vpn_gateway_id
}

resource "aws_route" "nat_gw_route" {
  for_each               = var.subnets
  route_table_id         = aws_route_table.tables[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = var.nat_gw_id
}

# ==================================================================
# Route Table Associations
# ==================================================================

resource "aws_route_table_association" "association" {
  for_each       = var.subnets
  subnet_id      = aws_subnet.vpn_subnets[each.key].id
  route_table_id = aws_route_table.tables[each.key].id
}
