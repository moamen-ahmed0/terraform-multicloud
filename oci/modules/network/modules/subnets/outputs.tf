# ------------------------------------------------------------------
# Network / Subnets module: outputs
# ------------------------------------------------------------------

output "subnet_ids" {
  description = "Map of subnet name to OCID"
  value       = { for k, v in oci_core_subnet.this : k => v.id }
}

output "private_security_list_id" {
  description = "OCID of the private security list"
  value       = oci_core_security_list.private.id
}
