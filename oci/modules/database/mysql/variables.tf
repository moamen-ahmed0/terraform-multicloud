# ------------------------------------------------------------------
# Database / MySQL module: inputs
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
  description = "KMS vault management endpoint used to create the MySQL encryption key."
}

variable "region" {
  type        = string
  description = "OCI region — used in IAM policy statements for object storage."
}

variable "availability_domain" {
  type        = string
  description = "Availability domain for the MySQL DB system."
}

variable "vcn_id" {
  type        = string
  description = "VCN OCID — used to create the MySQL NSG."
}

variable "vcn_cidr" {
  type        = string
  description = "Primary CIDR block of the VCN — used to scope MySQL NSG ingress rules."
}

variable "allowed_cidrs" {
  type        = list(string)
  default     = []
  description = "Extra CIDR blocks allowed to reach the MySQL port, on top of the VCN CIDR. One NSG ingress rule is created per CIDR."
}

variable "configurations" {
  type = list(object({
    name  = string
    value = string
  }))
  default     = []
  description = "MySQL system variables for a custom DB configuration (like an RDS parameter group)."
}

variable "db_system" {
  type = object({
    subnet_id               = string
    shape_name              = optional(string, "MySQL.2")
    mysql_version           = optional(string, "8.4.9")
    data_storage_size_in_gb = optional(number, 50)
    max_storage_size_in_gb  = optional(number, null)
    is_highly_available     = optional(bool, false)
    backup_enabled          = optional(bool, true)
    backup_retention_days   = optional(number, 7)
    backup_window           = optional(string, "01:00")
    pitr_enabled            = optional(bool, true)
    maintenance_window      = optional(string, "Sun 03:00")
    is_delete_protected     = optional(bool, true)
    restore = optional(object({
      source_type    = string
      backup_id      = optional(string, null)
      db_system_id   = optional(string, null)
      recovery_point = optional(string, null)
    }), null)
  })
  description = "OCI MySQL DB system configuration."

  validation {
    condition     = !(var.db_system.is_highly_available && var.db_system.shape_name == "MySQL.Free")
    error_message = "HA is not supported on the MySQL.Free shape. Either set is_highly_available = false, or pick a paid shape (e.g. MySQL.2)."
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
    condition     = try(var.db_system.restore.source_type, "") != "PITR" || try(var.db_system.restore.db_system_id, null) != null
    error_message = "db_system.restore.db_system_id is required when restore.source_type is \"PITR\"."
  }

  validation {
    condition     = try(var.db_system.restore.recovery_point, null) == null || can(formatdate("YYYY-MM-DD'T'hh:mm:ssZ", var.db_system.restore.recovery_point))
    error_message = "db_system.restore.recovery_point must be an RFC 3339 timestamp, e.g. \"2026-07-26T15:30:00Z\"."
  }
}

# ==================================================================
# Read replicas
# ==================================================================

variable "read_replicas" {
  type = object({
    is_delete_protected = optional(bool, true)
    shape_name          = optional(string, null)
    mysql_version       = optional(string, null)
    configuration_id    = optional(string, null)
  })
  default     = null
  description = <<-EOT
    Read-only replica of the DB system. Set to create one; omit for none.
    Needs a source shape of MySQL.8 or larger. Null fields inherit from the source.
    A delete-protected replica also blocks deleting the source DB system.
  EOT

  # MySQL.<n> is named for its ECPU count (OCPUs are half). OCI needs 8 ECPUs /
  # 4 OCPUs for a replica, so MySQL.8 is the smallest shape that works.
  validation {
    condition = var.read_replicas == null || (
      can(regex("^MySQL\\.[0-9]+$", var.db_system.shape_name)) &&
      tonumber(split(".", var.db_system.shape_name)[1]) >= 8
    )
    error_message = "Read replicas require a source shape of MySQL.8 or larger (min 8 ECPUs / 4 OCPUs). Set db_system.shape_name accordingly, or remove read_replicas."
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
