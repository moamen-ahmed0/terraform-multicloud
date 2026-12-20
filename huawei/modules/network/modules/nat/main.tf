# ------------------------------------------------------------------
# Network / NAT module: resources
# ------------------------------------------------------------------

# ==================================================================
# Shared Bandwidth
# ==================================================================
# ==================================================================
# EIP  (joins the shared bandwidth above)
# ==================================================================
resource "huaweicloud_vpc_eip" "this" {
  publicip {
    type = "5_bgp"
  }

  bandwidth {
    name        = "${local.base_name}-nat-eip"
    size        = 100
    share_type  = "PER"
    charge_mode = "traffic"
  }

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-nat-eip"
  })
}

# ==================================================================
# NAT Gateway
# ==================================================================
resource "huaweicloud_nat_gateway" "this" {
  name        = var.name
  description = "SNAT for private subnets - ${var.environment}"
  spec        = "1"
  vpc_id      = var.vpc_id
  subnet_id   = var.subnet_ids[var.subnet_name]

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-nat"
  })
}

# ==================================================================
# SNAT Rules
# ==================================================================
resource "huaweicloud_nat_snat_rule" "this" {
  for_each = var.snat_subnet_ids

  nat_gateway_id = huaweicloud_nat_gateway.this.id
  subnet_id      = each.value
  floating_ip_id = huaweicloud_vpc_eip.this.id
  source_type    = 0
}
