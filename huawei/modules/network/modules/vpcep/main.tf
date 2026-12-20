# ------------------------------------------------------------------
# Network / VPC Endpoints module: resources
# ------------------------------------------------------------------

# ==================================================================
# Endpoints
# ==================================================================

resource "huaweicloud_vpcep_endpoint" "this" {
  for_each   = local.interface_service_ids
  service_id = each.value
  vpc_id     = var.vpc_id
  network_id = var.subnet_ids[var.subnet_name]
  enable_dns = true

  tags = merge(var.common_tags, {
    Name = "${local.base_name}-vpcep"
  })

}

# Regional OBS gateway endpoint.
resource "huaweicloud_vpcep_endpoint" "obs_gateway" {
  service_id = local.obs_gateway_service_id
  vpc_id     = var.vpc_id

  tags = merge(var.common_tags, {
    Name       = "${local.base_name}-obs-vpcep"
    OBSService = "regional"
  })

  lifecycle {
    precondition {
      condition     = local.obs_gateway_service_id != null && local.obs_gateway_service_id != ""
      error_message = "The regional OBS gateway VPCEP service ID must be non-empty."
    }
  }
}


resource "terraform_data" "validate_required_services" {
  input = local.service_ids

  lifecycle {
    precondition {
      condition     = length(local.missing_services) == 0
      error_message = "VPCEP services not found in this region: ${join(", ", sort(tolist(local.missing_services)))}."
    }
  }
}
