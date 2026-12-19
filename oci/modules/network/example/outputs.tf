# ------------------------------------------------------------------
# Network example: outputs
# ------------------------------------------------------------------

output "vcn_id" {
  value = module.network.vcn_id
}

output "subnet_ids" {
  value = module.network.subnet_ids
}

output "route_table_ids" {
  value = module.network.route_table_ids
}

output "peering_lpg_ids" {
  value = module.network.peering_lpg_ids
}

output "peering_status" {
  value = module.network.peering_status
}
