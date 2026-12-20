# ------------------------------------------------------------------
# Network / VPC module: resources
# ------------------------------------------------------------------

# ==================================================================
# locals
# ==================================================================
locals {
  base_name = join("-", compact([var.name_prefix, var.environment]))
}

# ==================================================================
# VPC
# ==================================================================
resource "huaweicloud_vpc" "this" {
  name = "${local.base_name}-vpc"
  cidr = var.vpc_cidr

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-vpc"
  })

}

# ==================================================================
# Flow Logs
# ==================================================================
resource "huaweicloud_lts_group" "flow_log" {
  group_name  = "${local.base_name}-vpc-flow-logs"
  ttl_in_days = 365

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-vpc-flow-logs"
  })
}

resource "huaweicloud_lts_stream" "flow_log" {
  group_id    = huaweicloud_lts_group.flow_log.id
  stream_name = "${local.base_name}-vpc-flow-logs"

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-vpc-flow-logs"
  })
}

resource "huaweicloud_vpc_flow_log" "this" {
  name          = "${local.base_name}-vpc-flow-log"
  description   = "Traffic logs for ${local.base_name}-vpc"
  resource_type = "vpc"
  resource_id   = huaweicloud_vpc.this.id
  traffic_type  = "all"
  log_group_id  = huaweicloud_lts_group.flow_log.id
  log_stream_id = huaweicloud_lts_stream.flow_log.id
}
