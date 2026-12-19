# ------------------------------------------------------------------
# Network / Route Tables module: resources
# ------------------------------------------------------------------

# ==================================================================
# Route Table
# ==================================================================

resource "oci_core_route_table" "this" {
  for_each = var.route_tables

  display_name   = "${each.key}-routeTable"
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id

  dynamic "route_rules" {
    for_each = each.value.rules

    content {
      description       = lookup(route_rules.value, "description", null)
      destination       = route_rules.value.destination
      destination_type  = route_rules.value.destination_type
      network_entity_id = route_rules.value.network_entity_id
    }
  }

  defined_tags = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}

  lifecycle {
    create_before_destroy = true
  }
}
