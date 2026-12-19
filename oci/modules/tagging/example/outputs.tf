# ------------------------------------------------------------------
# Tagging example: outputs
# ------------------------------------------------------------------

output "namespace" {
  description = "Governance tag namespace name — pass to other modules as tag_namespace."
  value       = module.tagging.namespace
}

output "tag_ids" {
  description = "Map of tag key name => tag definition OCID."
  value       = module.tagging.tag_ids
}
