# ------------------------------------------------------------------
# Database module: resources
# ------------------------------------------------------------------

# ==================================================================
# Locals
# ==================================================================

locals {
  rds_databases = yamldecode(file(var.rds_config_file))
}

# ==================================================================
# RDS Module
# ==================================================================

module "rds" {
  source = "./modules/rds"

  for_each = local.rds_databases

  # General
  scope       = each.value.scope
  environment = var.environment
  name_prefix = var.name_prefix
  vpc_id      = var.vpc_id
  subnet_ids  = var.subnet_ids[each.value.subnet_ids]


  # Module-wide CIDRs plus any extra ones this database lists in the YAML.
  allowed_cidr_blocks = concat(var.allowed_cidr_blocks, try(each.value.additional_allowed_cidr_blocks, []))

  # Destinations this database may reach on the DB port (replication).
  egress_cidr_blocks = try(each.value.egress_cidr_blocks, [])

  secret_recovery_window_in_days = var.secret_recovery_window_in_days

  # Absent keys pass null; the submodule's optional() defaults apply.
  db_instance = {
    engine                      = each.value.engine
    engine_version              = each.value.engine_version
    instance_class              = each.value.instance_class
    allocated_storage           = each.value.storage
    storage_type                = try(each.value.storage_type, null)
    max_allocated_storage       = try(each.value.max_allocated_storage, null)
    storage_encrypted           = try(each.value.storage_encrypted, null)
    multi_az                    = try(each.value.multi_az, null)
    deletion_protection         = try(each.value.deletion_protection, null)
    backup_retention_period     = try(each.value.backup_retention_period, null)
    backup_window               = try(each.value.backup_window, null)
    copy_tags_to_snapshot       = try(each.value.copy_tags_to_snapshot, null)
    skip_final_snapshot         = try(each.value.skip_final_snapshot, null)
    final_snapshot_identifier   = try(each.value.final_snapshot_identifier, null)
    snapshot_id                 = try(each.value.snapshot_id, null)
    allow_major_version_upgrade = try(each.value.allow_major_version_upgrade, null)
    auto_minor_version_upgrade  = try(each.value.auto_minor_version_upgrade, null)
    apply_immediately           = try(each.value.apply_immediately, null)
    maintenance_window          = try(each.value.maintenance_window, null)
  }

  # Parameter Group
  parameters = try(each.value.parameters, [])

  # Option Group
  options = try(each.value.options, [])

  # Omit for engine defaults; a list replaces them, [] disables.
  enabled_cloudwatch_logs_exports = try(each.value.enabled_cloudwatch_logs_exports, null)

  # Whatever subset the YAML supplies; the submodule's optional() defaults
  # fill the rest. No adopt block = greenfield.
  adopt = try(each.value.adopt, {})

  # Extra tags (e.g. BackupPlan for AWS Backup selection); override defaults.
  tags = try(each.value.tags, {})
}
