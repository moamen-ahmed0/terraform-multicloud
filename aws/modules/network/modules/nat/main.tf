# ------------------------------------------------------------------
# Network / NAT module: resources
# ------------------------------------------------------------------

# ==================================================================
# NAT Gateway
#
# Split out of the vpc module to keep the graph acyclic: it needs a
# public subnet, and route tables need it.
# ==================================================================

resource "aws_eip" "nat_eip" {
  tags = {
    Name        = "${local.base_name}-main-nat-eip"
    Environment = var.environment
    Scope       = var.scope
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = var.public_subnet_id

  tags = {
    Name        = "${local.base_name}-main-nat-gw"
    Environment = var.environment
    Scope       = var.scope
  }
}
