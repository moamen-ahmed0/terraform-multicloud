# ------------------------------------------------------------------
# Object Storage module: outputs
# ------------------------------------------------------------------

output "buckets" {
  description = "Map of input bucket name => { bucket_name, namespace }"
  value = {
    for name in local.bucket_names : name => {
      bucket_name = oci_objectstorage_bucket.this[name].name
      namespace   = oci_objectstorage_bucket.this[name].namespace
    }
  }
}
