# ------------------------------------------------------------------
# S3 module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name, e.g. staging or production."
}

variable "buckets_file" {
  type        = string
  description = "Path to a YAML file listing bucket names under the `buckets` key. Names are used as written and must be globally unique."
}

variable "force_destroy" {
  type        = bool
  default     = false
  description = "Allow Terraform to delete buckets that still hold objects. Keep false outside test setups."
}

variable "noncurrent_version_expiration_days" {
  type        = number
  default     = 90
  description = "Days to keep old object versions before they are deleted."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
