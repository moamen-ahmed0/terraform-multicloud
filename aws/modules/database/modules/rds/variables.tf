# ------------------------------------------------------------------
# Database / RDS module: inputs
# ------------------------------------------------------------------

variable "scope" {
  type        = string
  description = "Database name. Feeds the identifier, the secret path and the tags. NOT the master username — that is derived from environment."
}

variable "environment" {
  type        = string
  description = "Environment name (e.g., staging, prod, dev)"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where the database will be created"
}

variable "subnet_ids" {
  type        = list(string)
  description = "List of subnet IDs for the database subnet group"
}

variable "allowed_cidr_blocks" {
  type        = list(string)
  nullable    = false
  description = "Source CIDRs allowed to reach the DB port (e.g. the VPC CIDR). No default on purpose — the caller must decide."
}

variable "egress_cidr_blocks" {
  type        = list(string)
  nullable    = false
  default     = []
  description = "Destinations the instance may reach on the DB port, e.g. the source it replicates from. Empty leaves egress unmanaged."
}


variable "db_instance" {
  type = object({
    engine                      = string
    engine_version              = string
    instance_class              = string
    allocated_storage           = number
    storage_type                = optional(string, "gp2")
    max_allocated_storage       = optional(number, 0)
    storage_encrypted           = optional(bool, true)
    multi_az                    = optional(bool, false)
    deletion_protection         = optional(bool, true)
    backup_retention_period     = optional(number, 7)
    backup_window               = optional(string, null)
    copy_tags_to_snapshot       = optional(bool, false)
    skip_final_snapshot         = optional(bool, false)
    final_snapshot_identifier   = optional(string, null)
    snapshot_id                 = optional(string, null)
    allow_major_version_upgrade = optional(bool, true)
    auto_minor_version_upgrade  = optional(bool, false)
    apply_immediately           = optional(bool, true)
    maintenance_window          = optional(string, "sat:02:00-sat:03:00")
  })
  description = "RDS instance configuration"

  validation {
    condition     = contains(["mysql", "postgres", "sqlserver-ex"], var.db_instance.engine)
    error_message = "db_instance.engine must be one of: mysql, postgres, sqlserver-ex."
  }

  # mysql/sqlserver-ex derive their group family from major.minor.
  validation {
    condition     = var.db_instance.engine == "postgres" || length(split(".", var.db_instance.engine_version)) >= 2
    error_message = "db_instance.engine_version for mysql/sqlserver-ex must include at least major.minor (e.g. \"8.0.43\", not \"8\")."
  }
}

variable "secret_recovery_window_in_days" {
  type        = number
  default     = 30
  description = "Secrets Manager recovery window. 0 frees the secret name immediately so a destroy/re-apply can reuse it; 30 for prod."

  validation {
    condition     = var.secret_recovery_window_in_days == 0 || (var.secret_recovery_window_in_days >= 7 && var.secret_recovery_window_in_days <= 30)
    error_message = "secret_recovery_window_in_days must be 0, or between 7 and 30."
  }
}

variable "parameters" {
  type = list(object({
    name         = string
    value        = string
    apply_method = optional(string, "pending-reboot")
  }))
  default     = []
  description = "List of DB parameters to set in the custom parameter group."
}

variable "options" {
  type = list(object({
    option_name = string
    port        = optional(number, null)
    option_settings = optional(list(object({
      name  = string
      value = string
    })), [])
  }))
  default     = []
  description = "List of options to add to the custom option group (e.g. MARIADB_AUDIT_PLUGIN, MEMCACHED)."
}

variable "enabled_cloudwatch_logs_exports" {
  type        = list(string)
  default     = null
  description = "Log types to export. null uses the engine defaults; an explicit list replaces them, so [] disables exports."
}

# ==================================================================
# Adoption
# ==================================================================

variable "adopt" {
  type = object({
    # ForceNew — a wrong value destroys the database and builds an empty one.
    identifier = optional(string, null)

    # Defaults to "<environment>_admin".
    master_username = optional(string, null)

    # false: no random password, no secret, nothing that could reset the live
    # credentials. Required when adopting a database this module never built.
    manage_master_password = optional(bool, true)

    # Attach an object that already exists instead of creating one. The only
    # way to attach a group shared by more than one database. An adopted group
    # is attached as-is, so `parameters` / `options` alongside are ignored.
    subnet_group_name    = optional(string, null)
    parameter_group_name = optional(string, null)
    option_group_name    = optional(string, null)
    security_group_ids   = optional(list(string), null)
  })
  default     = {}
  nullable    = false
  description = "Overrides for a database that already exists. Empty means greenfield: every name computed, every supporting resource created."
}

variable "tags" {
  type        = map(string)
  default     = {}
  nullable    = false
  description = "Extra tags on every resource of this database. Overrides a default tag with the same key."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
