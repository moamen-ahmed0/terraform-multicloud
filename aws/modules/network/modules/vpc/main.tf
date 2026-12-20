# ------------------------------------------------------------------
# Network / VPC module: resources
# ------------------------------------------------------------------

# ==================================================================
# VPC
# ==================================================================

resource "aws_vpc" "vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${local.base_name}-${var.scope}"
    Environment = var.environment
    Scope       = var.scope
  }
}

# ==================================================================
# Internet Gateway
# ==================================================================

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name        = "${local.base_name}-main-igw"
    Environment = var.environment
    Scope       = var.scope
  }
}

# ==================================================================
# VPN Gateway
# ==================================================================

resource "aws_vpn_gateway" "vpn_gw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "${local.base_name}-VPG"
  }
}

# ==================================================================
# Default Security Group
# ==================================================================

resource "aws_security_group" "default" {
  description = "Default security group to allow inbound/outbound from the VPC"
  name        = "${local.base_name}-${var.scope}-default-sg"
  vpc_id      = aws_vpc.vpc.id
  depends_on  = [aws_vpc.vpc]

  ingress {
    description = "allow all traffic from self"
    from_port   = "0"
    to_port     = "0"
    protocol    = "-1"
    self        = true
  }

  egress {
    description = "allow all outbount traffic to self"
    from_port   = "0"
    to_port     = "0"
    protocol    = "-1"
    self        = true
  }

  # Lowercase "scope" is intentional — legacy tag key, renaming it diffs.
  tags = {
    Name        = "${local.base_name}-${var.scope}-default-sg"
    Environment = var.environment
    scope       = var.scope
  }
}
