# ------------------------------------------------------------------
# Network / VPC Endpoints module: local values
# ------------------------------------------------------------------

# ==================================================================
# Service Lookup
# ==================================================================

data "huaweicloud_vpcep_public_services" "required" {
  for_each = local.services

  service_name = each.key
}

# ==================================================================
# Locals
# ==================================================================

locals {
  # Regional OBS gateway VPCEP service UUID (the default is for af-north-1).
  obs_gateway_service_id = var.obs_gateway_service_id

  # SWR is interface service. OBS is handled separately as a gateway.
  services = toset(concat(
    ["swr"],
    tolist(var.required_services)
  ))
  discovered_service_ids = {
    for service in local.services :
    service => try([
      for s in data.huaweicloud_vpcep_public_services.required[service].services : s.id
      if s.service_type == "interface" && endswith(lower(s.service_name), ".${service}")
    ][0], null)
  }

  service_ids = {
    for service, service_id in local.discovered_service_ids :
    service => service_id
    if service_id != null && service_id != ""
  }

  interface_service_ids = {
    for service, service_id in local.service_ids :
    service => service_id
    if contains(["swr"], service)
  }

  missing_services = setsubtract(var.required_services, toset(keys(local.service_ids)))
}
