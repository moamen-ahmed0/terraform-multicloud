# ------------------------------------------------------------------
# Database / RDS module: local values
# ------------------------------------------------------------------
# Data source: query available zones in region
data "huaweicloud_availability_zones" "this" {}

locals {
  # Naming convention: <env>-<name>-db
  identifier        = lower(replace("${local.base_name}-${var.name}-db", "_", "-"))
  autoscale_enabled = var.db_instance.max_allocated_storage > 0

  # Flavor IDs are Huawei-managed values and must be passed through unchanged.
  flavor = var.db_instance.flavor

  # Select availability zone(s)
  availability_zones = var.availability_zones != null ? var.availability_zones : slice(
    data.huaweicloud_availability_zones.this.names,
    0,
    var.db_instance.multi_az ? min(2, length(data.huaweicloud_availability_zones.this.names)) : 1
  )

  # Maintenance window time parsing (HH:MM-HH:MM)
  maintain_begin = try(split("-", var.db_instance.maintenance_window)[0], null)
  maintain_end   = try(split("-", var.db_instance.maintenance_window)[1], null)

  # Engine definitions mapping
  db_engines = {
    mysql    = { type = "MySQL", template_type = "mysql", port = 3306, ha_mode = "semisync" }
    postgres = { type = "PostgreSQL", template_type = "postgresql", port = 5432, ha_mode = "sync" }
  }

  engine              = local.db_engines[var.db_instance.engine]
  db_type             = local.engine.type
  db_port             = local.engine.port
  master_password     = random_password.master_password.result
  ha_replication_mode = var.db_instance.multi_az ? coalesce(var.ha_replication_mode, local.engine.ha_mode) : null

  # Engine parameter overrides as a name => value map for the parameter template
  parameters = { for p in var.parameters : p.name => p.value }

  # Standard default template for the engine version - skips the
  # HighPerformance edition that shares the same engine version
  default_template_id = try([
    for c in data.huaweicloud_rds_parametergroups.default.configurations : c.id
    if !strcontains(lower(c.name), "highperformance")
  ][0], null)

  # No parameters -> Huawei's default template, otherwise the custom one
  param_group_id = length(local.parameters) > 0 ? huaweicloud_rds_parametergroup.this[0].id : local.default_template_id

  # SQL audit - same for every instance, not an input.
  sql_audit = {
    # 12 months of history (PCI DSS 10.5.1). Max is 732.
    keep_days = 365

    # Keep existing logs if audit is ever turned off or the resource removed.
    reserve_auditlogs = true

    # MySQL only - PostgreSQL rejects audit_types.
    # Account/privilege changes, DDL and writes. SELECT and transaction
    # statements are left out: very high volume and they slow the instance.
    audit_types = var.db_instance.engine == "mysql" ? [
      "CREATE_USER", "DROP_USER", "RENAME_USER", "GRANT", "REVOKE",
      "CREATE", "ALTER", "DROP", "RENAME", "TRUNCATE",
      "INSERT", "UPDATE", "DELETE", "REPLACE",
    ] : null
  }

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "database"
    Team        = "platform-infrastructure"
  }
}
