# ------------------------------------------------------------------
# Database module: local values
# ------------------------------------------------------------------
locals {
  rds_instances = yamldecode(file(var.rds_config_file))

  # True when any database wants autoscaling.
  autoscaling_needed = anytrue([
    for db in values(local.rds_instances) : try(db.max_storage_size, 0) > 0
  ])
}
