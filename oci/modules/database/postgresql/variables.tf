# ------------------------------------------------------------------
# Database / PostgreSQL module: inputs
# ------------------------------------------------------------------

variable "scope" {
  type        = string
  description = "Database name/scope identifier."
}

variable "environment" {
  type        = string
  description = "Environment name (e.g., staging, prod, dev)."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where the database will be created."
}

variable "vault_id" {
  type        = string
  description = "OCI Vault OCID where credentials are stored."
  default     = null
}

variable "vault_management_endpoint" {
  type        = string
  description = "KMS vault management endpoint used to create the PostgreSQL encryption key."
}

variable "availability_domain" {
  type        = string
  description = "Availability domain for the PostgreSQL DB system."
}

variable "vcn_id" {
  type        = string
  description = "VCN OCID — used to create the PostgreSQL NSG."
}

variable "vcn_cidr" {
  type        = string
  description = "Primary CIDR block of the VCN — used to scope PostgreSQL NSG ingress rules."
}

variable "allowed_cidrs" {
  type        = list(string)
  default     = []
  description = "Extra CIDR blocks allowed to reach the PostgreSQL port, on top of the VCN CIDR. One NSG ingress rule is created per CIDR."
}

variable "configurations" {
  type = list(object({
    name  = string
    value = string
  }))
  default     = []
  description = "PostgreSQL configuration parameter overrides, list of { name, value } (like an RDS parameter group). When set, a custom oci_psql_configuration is created and attached to the DB system."
}

variable "db_system" {
  type = object({
    subnet_id                   = string
    shape                       = optional(string, "VM.Standard.E6.Flex")
    db_version                  = optional(string, "17")
    instance_count              = optional(number, 1)
    instance_ocpu_count         = optional(number, 2)
    instance_memory_size_in_gbs = optional(number, 16)
    storage_gbs                 = optional(number, 200)
    backup_enabled              = optional(bool, true)
    backup_retention_days       = optional(number, 14)
    backup_window               = optional(string, "02:00")
    pitr_enabled                = optional(bool, true)
    maintenance_window          = optional(string, "SUN 03:00")
    restore = optional(object({
      source_type     = string
      backup_id       = optional(string, null)
      db_system_id    = optional(string, null)
      time_to_restore = optional(string, null)
    }), null)
  })
  description = "OCI PostgreSQL DB system configuration."

  validation {
    condition     = contains([200, 400, 800, 1600, 3200, 6400, 12800, 25600, 51200], var.db_system.storage_gbs)
    error_message = "db_system.storage_gbs must be one of the supported OCI_OPTIMIZED_STORAGE tier sizes: 200, 400, 800, 1600, 3200, 6400, 12800, 25600, 51200."
  }

  validation {
    condition     = var.db_system.restore == null || contains(["BACKUP", "PITR"], try(var.db_system.restore.source_type, ""))
    error_message = "db_system.restore.source_type must be either \"BACKUP\" or \"PITR\"."
  }

  validation {
    condition     = try(var.db_system.restore.source_type, "") != "BACKUP" || try(var.db_system.restore.backup_id, null) != null
    error_message = "db_system.restore.backup_id is required when restore.source_type is \"BACKUP\"."
  }

  validation {
    condition = try(var.db_system.restore.source_type, "") != "PITR" || (
      try(var.db_system.restore.db_system_id, null) != null && try(var.db_system.restore.time_to_restore, null) != null
    )
    error_message = "db_system.restore.db_system_id and restore.time_to_restore are both required when restore.source_type is \"PITR\"."
  }

  validation {
    condition     = try(var.db_system.restore.time_to_restore, null) == null || can(formatdate("YYYY-MM-DD'T'hh:mm:ssZ", var.db_system.restore.time_to_restore))
    error_message = "db_system.restore.time_to_restore must be an RFC 3339 timestamp, e.g. \"2026-07-26T15:30:00Z\"."
  }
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
