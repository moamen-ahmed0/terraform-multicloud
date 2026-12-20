# ------------------------------------------------------------------
# Network / Route Tables module: resources
# ------------------------------------------------------------------

# ==================================================================
# Route Tables
# ==================================================================

resource "aws_route_table" "this" {
  for_each = var.route_tables

  vpc_id = var.vpc_id

  tags = {
    Name        = "${local.base_name}-${var.scope}-${each.key}-route-table"
    Environment = var.environment
    Scope       = var.scope
  }
}

# ==================================================================
# Routes
# ==================================================================

# Standalone aws_route only (never inline route blocks) — the legacy
# module used standalone routes; switching styles would show a diff.

locals {
  # { rt => { route => cfg } } -> { "rt.route" => cfg + route_table_key }.
  routes = merge([
    for rt_key, rt in var.route_tables : {
      for route_key, route in rt.routes : "${rt_key}.${route_key}" => merge(route, { route_table_key = rt_key })
    }
  ]...)
}

resource "aws_route" "this" {
  for_each = local.routes

  route_table_id         = aws_route_table.this[each.value.route_table_key].id
  destination_cidr_block = each.value.destination_cidr_block
  gateway_id             = each.value.gateway_id
  nat_gateway_id         = each.value.nat_gateway_id
}

# ==================================================================
# Route Table Associations
# ==================================================================

resource "aws_route_table_association" "this" {
  for_each = var.associations

  subnet_id      = var.subnet_ids[each.key]
  route_table_id = aws_route_table.this[each.value].id
}
