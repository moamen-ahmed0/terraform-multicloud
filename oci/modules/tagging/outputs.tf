# ------------------------------------------------------------------
# Tagging module: outputs
# ------------------------------------------------------------------

output "namespace" {
  description = "Name of the governance tag namespace. Pass this to other modules as their `tag_namespace` variable."
  value       = oci_identity_tag_namespace.this.name
}

output "namespace_id" {
  description = "OCID of the governance tag namespace."
  value       = oci_identity_tag_namespace.this.id
}

output "tag_ids" {
  description = "Map of tag key name => tag definition OCID (namespace.key)."
  value       = { for k, t in oci_identity_tag.this : k => t.id }
}
