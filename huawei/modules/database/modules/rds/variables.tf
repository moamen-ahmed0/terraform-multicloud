# ------------------------------------------------------------------
# Database / RDS module: inputs
# ------------------------------------------------------------------
variable "name" {
  type        = string
  description = "RDS instance logical name."
}

variable "environment" {
  type        = string
  description = "Environment prefix."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID."
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID."
}

variable "allowed_cidr_blocks" {
  type        = list(string)
  description = "Allowed ingress CIDRs."
  default     = []
}

variable "egress_cidr_blocks" {
  type        = list(string)
  description = "Destinations the instance may reach on the DB port, e.g. the source of a replica."
  default     = []
}

variable "availability_zones" {
  type        = list(string)
  description = "Explicit list of availability zones."
  default     = null
}

variable "ha_replication_mode" {
  type        = string
  description = "HA replication mode override. MySQL: async/semisync, PostgreSQL: async/sync. Only valid when multi_az is true."
  default     = null

  validation {
    condition = var.ha_replication_mode == null ? true : (
      var.db_instance.multi_az && contains(
        var.db_instance.engine == "mysql" ? ["async", "semisync"] : ["async", "sync"],
        var.ha_replication_mode
      )
    )
    error_message = "ha_replication_mode needs multi_az = true and must be async/semisync for MySQL or async/sync for PostgreSQL."
  }
}

variable "parameters" {
  type = list(object({
    name  = string
    value = string
  }))
  description = "Engine parameter overrides, applied through a parameter template. Removing an entry resets it to the engine default."
  default     = []
}

variable "db_instance" {
  type = object({
    engine                     = string
    engine_version             = string
    flavor                     = string
    allocated_storage          = number
    max_allocated_storage      = optional(number, 0)
    multi_az                   = optional(bool, false)
    time_zone                  = optional(string, "UTC+03:00")
    backup_retention_days      = optional(number, 7)
    backup_window              = optional(string, "02:00-03:00")
    auto_minor_version_upgrade = optional(bool, false)
    maintenance_window         = optional(string, null)
    lower_case_table_names     = optional(string, "0")
    binlog_retention_hours     = optional(number, null)
  })
  description = "RDS instance configuration."

  validation {
    condition     = contains(["mysql", "postgres"], var.db_instance.engine)
    error_message = "db_instance.engine must be mysql or postgres."
  }

  validation {
    condition     = contains(["0", "1"], var.db_instance.lower_case_table_names)
    error_message = "db_instance.lower_case_table_names must be \"0\" or \"1\"."
  }

  validation {
    condition     = var.db_instance.binlog_retention_hours == null ? true : (var.db_instance.binlog_retention_hours >= 0 && var.db_instance.binlog_retention_hours <= 168)
    error_message = "db_instance.binlog_retention_hours must be between 0 and 168."
  }

  validation {
    condition = var.db_instance.multi_az == endswith(
      lower(var.db_instance.flavor),
      ".ha"
    )
    error_message = "Multi-AZ instances require an .ha flavor; single-AZ instances require a non-.ha flavor."
  }
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
