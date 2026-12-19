# ------------------------------------------------------------------
# Object Storage example: outputs
# ------------------------------------------------------------------

output "buckets" {
  description = "Map of bucket name => { bucket_name, namespace, par_url }"
  value       = module.object_storage.buckets
}
