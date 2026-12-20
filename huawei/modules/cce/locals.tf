# ------------------------------------------------------------------
# CCE module: local values
# ------------------------------------------------------------------
locals {
  yaml_filepath = var.cce_yaml_path != "" ? var.cce_yaml_path : "${path.module}/example/cce.yaml"

  # YAML top-level key "node_pools" contains the pool map
  raw_node_pools = yamldecode(file(local.yaml_filepath)).node_pools

  # Standardize node-pool attributes and resolve subnet IDs
  node_pools = {
    for pool_name, pool in local.raw_node_pools : pool_name => {
      name = pool_name

      desired_size = try(
        pool.desired_size,
        try(pool.count, 1)
      )

      min_size = try(
        pool.min_size,
        try(pool.desired_size, try(pool.count, 1))
      )

      max_size = try(
        pool.max_size,
        try(pool.desired_size, try(pool.count, 1))
      )

      instance_type = try(
        pool.instance_type,
        try(pool.flavor, "s7n.xlarge.2")
      )

      # Resolve subnet name -> subnet ID from the network module map
      subnet_id = try(
        var.subnet_ids[try(pool.subnet, pool.subnet_name)],
        try(pool.subnet, try(pool.subnet_id, ""))
      )

      boot_volume_size = try(pool.boot_volume_size, 100)
    }
  }

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "cce"
    Team        = "platform-infrastructure"
  }
}
