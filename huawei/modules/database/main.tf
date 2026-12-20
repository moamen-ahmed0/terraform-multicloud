# ------------------------------------------------------------------
# Database module: resources
# ------------------------------------------------------------------

# ==================================================================
# Storage autoscaling agency
# ==================================================================

# Lets RDS resize volumes on our behalf. Without it autoscaling fails with
# DBS.3280839. Account-wide, so only one stack should own it.
resource "huaweicloud_identity_agency" "rds_autoscaling" {
  count = local.autoscaling_needed && var.manage_autoscaling_agency ? 1 : 0

  name                   = "RDSAccessProjectResource"
  description            = "Allows RDS to resize instance storage on your behalf."
  delegated_service_name = "op_svc_rds" # must be the classic agency, not the v5 one
  duration               = "FOREVER"

  # DBS AgencyPolicy carries rds:instance:extendSpace.
  project_role {
    project = var.region
    roles   = ["DBS AgencyPolicy"]
  }
}

# ==================================================================
# RDS Instances
# ==================================================================
module "rds" {
  source      = "./modules/rds"
  environment = var.environment
  name_prefix = var.name_prefix
  for_each    = local.rds_instances

  # Instance identity
  name               = each.value.name
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_ids[each.value.subnet_name]
  availability_zones = try(each.value.availability_zones, null)

  # DB port ingress sources - module-level for all databases, plus per-database extras.
  allowed_cidr_blocks = concat(var.allowed_cidr_blocks, try(each.value.additional_allowed_cidr_blocks, []))

  # DB port egress destinations - per database, only replicas need them.
  egress_cidr_blocks = try(each.value.egress_cidr_blocks, [])

  # Database settings - optional fields fall back to the rds module defaults
  db_instance = {
    flavor                     = each.value.flavor
    multi_az                   = try(each.value.multi_az, null)
    engine                     = each.value.db_engine
    engine_version             = each.value.db_engine_version
    allocated_storage          = each.value.volume_size
    max_allocated_storage      = try(each.value.max_storage_size, null)
    time_zone                  = try(each.value.time_zone, null)
    backup_window              = try(each.value.backup_start_time, null)
    backup_retention_days      = try(each.value.backup_keep_days, null)
    maintenance_window         = try(each.value.maintenance_window, null)
    auto_minor_version_upgrade = try(each.value.auto_minor_version_upgrade, null)
    lower_case_table_names     = try(each.value.lower_case_table_names, null)
    binlog_retention_hours     = try(each.value.binlog_retention_hours, null)
  }

  # Optional overrides
  ha_replication_mode = try(each.value.ha_replication_mode, null)

  # DB parameters
  parameters = try(each.value.parameters, [])

  depends_on = [huaweicloud_identity_agency.rds_autoscaling]
}
