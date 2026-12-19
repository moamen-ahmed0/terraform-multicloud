# ------------------------------------------------------------------
# Global: outputs
# ------------------------------------------------------------------

output "tag_namespace" {
  description = "Governance tag namespace. Set the same value as tag_namespace in every environment."
  value       = module.tagging.namespace
}
