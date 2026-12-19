# ------------------------------------------------------------------
# IAM module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name used in resource naming and tags (e.g. poc, staging, prod)."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID the workloads live in: $${compartment_id} in matching rules and policy statements is replaced with it, and generated credential secrets are created in it. Without tenancy_id, IAM resources are created here too, so it must then be the tenancy OCID (users/groups always live in the tenancy root)."
}

variable "tenancy_id" {
  type        = string
  default     = null
  description = "Tenancy OCID. When set, groups, users, dynamic groups and policies are created in the tenancy root while compartment_id can be a child compartment. When null, they are created in compartment_id."
}

variable "iam_file" {
  type        = string
  description = <<-EOT
    Path to a YAML file defining IAM resources under four optional top-level keys:
    `groups`, `users`, `dynamic_groups`, and `policies`. In dynamic-group matching
    rules and policy statements, the literal token $${compartment_id} is replaced
    with var.compartment_id. Per-user credential flags (api_key, auth_token,
    customer_secret_key) default to false; disable_console defaults to true
    (console login is off unless explicitly enabled).
  EOT
}

variable "vault_id" {
  type        = string
  default     = null
  description = "OCID of the KMS vault where generated user credentials are stored as secrets. Required only when a user enables a credential feature (api_key/auth_token/customer_secret_key)."
}

variable "vault_management_endpoint" {
  type        = string
  default     = null
  description = "KMS vault management endpoint used to create the credential encryption key. Required only when a user enables a credential feature."
}

variable "namespace" {
  type        = string
  default     = null
  description = "Object Storage namespace of the tenancy (e.g. \"mynamespace\"). Used to build the OCIR docker login username (<namespace>/<user-name>) stored in each auth-token secret. Optional: when unset and the auth_token feature is used, it is looked up automatically from the tenancy via the oci_objectstorage_namespace data source."
}

# ==================================================================
# Tagging mode
# ==================================================================

variable "use_defined_tags" {
  type        = bool
  default     = false
  description = "When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way."
}

variable "tag_namespace" {
  type        = string
  default     = "governance"
  description = "Name of the governance tag namespace created by the tagging module. Used when use_defined_tags is true."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}

variable "region" {
  type        = string
  default     = null
  description = "Region written into the API key configs stored in the vault. Set it when a user in iam_file has api_key: true."
}
