# ------------------------------------------------------------------
# Network / VCN module: outputs
# ------------------------------------------------------------------

output "vcn_id" {
  description = "OCID of the VCN."
  value       = oci_core_vcn.vcn.id
}

output "default_dhcp_options_id" {
  description = "OCID of the VCN's default DHCP options."
  value       = oci_core_vcn.vcn.default_dhcp_options_id
}

output "internet_gateway_id" {
  description = "OCID of the Internet Gateway."
  value       = oci_core_internet_gateway.igw.id
}

output "nat_gateway_id" {
  description = "OCID of the NAT Gateway."
  value       = oci_core_nat_gateway.nat.id
}

output "service_gateway_id" {
  description = "OCID of the Service Gateway."
  value       = oci_core_service_gateway.sgw.id
}

output "all_oci_services_cidr" {
  description = "CIDR for all OCI services (used as Service Gateway destination)."
  value       = data.oci_core_services.all_oci_services.services[0].cidr_block
}
