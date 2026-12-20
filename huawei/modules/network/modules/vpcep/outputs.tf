# ------------------------------------------------------------------
# Network / VPC Endpoints module: outputs
# ------------------------------------------------------------------

# ==================================================================
# Endpoint IDs
# ==================================================================

output "endpoint_ids" {
  description = "Map of non-OBS VPCEP endpoint IDs keyed by service name."
  value = {
    for service, endpoint in huaweicloud_vpcep_endpoint.this :
    service => endpoint.id
  }
}

# ==================================================================
# Endpoint IP Addresses
# ==================================================================

output "endpoint_ips" {
  description = "Map of interface VPCEP IP addresses keyed by service name. Gateway endpoints do not have an IP address."
  value = {
    for service, endpoint in huaweicloud_vpcep_endpoint.this :
    service => endpoint.ip_address
  }
}

# ==================================================================
# Endpoint Service IDs
# ==================================================================

output "service_ids" {
  description = "Map of Huawei public service IDs used to create the endpoints."
  value       = local.service_ids
}

output "obs_bucket_endpoint_ids" {
  description = "Map containing the regional OBS gateway endpoint ID. The legacy map key is retained for state compatibility."
  value = {
    data_bucket = huaweicloud_vpcep_endpoint.obs_gateway.id
  }
}


output "obs_gateway_service_id" {
  description = "Hard-coded UUID of the regional OBS gateway VPCEP service."
  value       = local.obs_gateway_service_id
}
