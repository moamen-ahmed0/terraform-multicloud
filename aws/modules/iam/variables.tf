# ------------------------------------------------------------------
# IAM module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name used in resource naming and tags (e.g. poc, staging, prod)."
}

variable "iam_file" {
  type        = string
  description = "Path to the YAML file defining the IAM `groups`, `users`, `roles` and `policies`. Policy and trust documents are JSON files referenced from it by path, resolved against `policy_dir` (default \"policies\", relative to the YAML file)."
}

variable "secret_recovery_window_days" {
  type        = number
  default     = 7
  description = "Recovery window, in days, before a deleted credential secret is permanently removed. Set to 0 to delete immediately, which lets a destroyed user's secret name be reused right away."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
