# ------------------------------------------------------------------
# Database / RDS module: local values
# ------------------------------------------------------------------

locals {
  db_port = {
    mysql        = 3306
    postgres     = 5432
    sqlserver-ex = 1433
  }[var.db_instance.engine]

  # Names are computed from a convention. var.adopt overrides them one at a
  # time for a database that already exists and must not be recreated.
  # Empty adopt = greenfield: everything computed, everything created.
  identifier = coalesce(var.adopt.identifier, lower(replace("${local.base_name}-${var.scope}-db", "_", "-")))

  # "<base_name>_admin" (staging_admin) — one master user per environment,
  # "-" turned into "_". MySQL allows 16 chars: keep name_prefix short.
  master_username = coalesce(var.adopt.master_username, replace("${local.base_name}_admin", "-", "_"))

  # A supporting resource is created only when it is not adopted. An adopted
  # group is attached as-is, so a parameters/options list alongside is ignored.
  create_subnet_group    = var.adopt.subnet_group_name == null
  create_security_group  = var.adopt.security_group_ids == null
  create_parameter_group = var.adopt.parameter_group_name == null && length(var.parameters) > 0
  create_option_group    = var.adopt.option_group_name == null && length(var.options) > 0 && var.db_instance.engine != "postgres"

  final_snapshot_identifier = var.db_instance.skip_final_snapshot ? null : coalesce(var.db_instance.final_snapshot_identifier, "${local.identifier}-final-snapshot")
  snapshot_identifier       = var.db_instance.snapshot_id != null && var.db_instance.snapshot_id != "" ? var.db_instance.snapshot_id : null

  # min() guards a version with no minor component.
  engine_version_parts = split(".", var.db_instance.engine_version)
  engine_major         = local.engine_version_parts[0]
  engine_major_minor   = join(".", slice(local.engine_version_parts, 0, min(2, length(local.engine_version_parts))))

  parameter_group_family = {
    mysql        = "mysql${local.engine_major_minor}"
    postgres     = "postgres${local.engine_major}"
    sqlserver-ex = "sqlserver-ex-${local.engine_major}.0"
  }[var.db_instance.engine]

  # Detaching a custom group must point at the engine default, not null —
  # null reads as "no change" and the group stays attached, undeletable.
  default_parameter_group_name = "default.${local.parameter_group_family}"
  default_option_group_name    = "default:${var.db_instance.engine}-${replace(local.engine_major_minor, ".", "-")}"

  # What the instance attaches. one() is null at count = 0, so precedence is:
  # adopted name, custom group, engine default.
  parameter_group_name = coalesce(
    var.adopt.parameter_group_name,
    one(aws_db_parameter_group.custom[*].name),
    local.default_parameter_group_name,
  )

  # PostgreSQL uses extensions, not option groups.
  option_group_name = var.db_instance.engine == "postgres" ? null : coalesce(
    var.adopt.option_group_name,
    one(aws_db_option_group.custom[*].name),
    local.default_option_group_name,
  )

  subnet_group_name  = coalesce(var.adopt.subnet_group_name, one(aws_db_subnet_group.subnet_group[*].name))
  security_group_ids = var.adopt.security_group_ids != null ? var.adopt.security_group_ids : aws_security_group.rds_security_group[*].id

  # A caller list replaces these; [] disables exports.
  default_cloudwatch_logs_exports = {
    mysql        = ["audit", "error", "general", "slowquery", "iam-db-auth-error"]
    postgres     = ["postgresql", "upgrade", "iam-db-auth-error"]
    sqlserver-ex = ["error"]
  }
  enabled_cloudwatch_logs_exports = distinct(
    var.enabled_cloudwatch_logs_exports != null
    ? var.enabled_cloudwatch_logs_exports
    : lookup(local.default_cloudwatch_logs_exports, var.db_instance.engine, [])
  )

  # var.tags goes last so a database can add tags or override these defaults.
  common_tags = merge({
    Environment = var.environment
    Scope       = var.scope
    Module      = "database"
    ManagedBy   = "Terraform"
    Team        = "platform/infrastructure"
  }, var.tags)
}
