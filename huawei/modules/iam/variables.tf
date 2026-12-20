# ------------------------------------------------------------------
# IAM module: inputs
# ------------------------------------------------------------------
variable "environment" {
  description = "Environment name used in resource naming and tags."
  type        = string
}

variable "region" {
  description = "Huawei Cloud region. IAM is global, but KMS and CSMS credential secrets are regional."
  type        = string
}

variable "account_id" {
  description = "Huawei Cloud account/domain ID used for policy template substitution. Defaults to the caller account."
  type        = string
  default     = null
}

variable "iam_file" {
  description = "Path to the YAML file defining groups, users, policies, and agencies."
  type        = string
}

variable "policy_dir" {
  description = "Directory holding JSON policy documents referenced from YAML. Defaults to the YAML directory."
  type        = string
  default     = null
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
