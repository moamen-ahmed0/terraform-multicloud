# ------------------------------------------------------------------
# Network / Flow Logs module: resources
# ------------------------------------------------------------------

# ==================================================================
# Flow Log Group
# ==================================================================

resource "oci_logging_log_group" "flow_log_group" {
  compartment_id = var.compartment_id
  display_name   = "${local.base_name}-vcn-flow-logs"
  description    = "Log group for VCN flow logs"

  defined_tags = var.defined_tags
}


# ==================================================================
# Flow Log
# ==================================================================

resource "oci_logging_log" "vcn_flow_log" {
  display_name       = "${local.base_name}-vcn-flow-log"
  log_group_id       = oci_logging_log_group.flow_log_group.id
  log_type           = "SERVICE"
  is_enabled         = true
  retention_duration = 180

  configuration {
    source {
      category    = "vcn"
      resource    = var.vcn_id
      service     = "flowlogs"
      source_type = "OCISERVICE"
    }
    compartment_id = var.compartment_id
  }

  defined_tags = var.defined_tags
}
