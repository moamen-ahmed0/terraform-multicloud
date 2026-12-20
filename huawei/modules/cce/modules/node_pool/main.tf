# ------------------------------------------------------------------
# CCE / Node Pool module: resources
# ------------------------------------------------------------------

# ==================================================================
# Node Pool Module — Resources
# ==================================================================
resource "huaweicloud_cce_node_pool" "this" {
  for_each = var.node_pools

  cluster_id = var.cluster_id
  name       = each.key

  flavor_id = each.value.instance_type
  subnet_id = each.value.subnet_id

  os       = "Huawei Cloud EulerOS 2.0" # EulerOS 2.9 is not supported on CCE v1.35+
  key_pair = var.key_pair               # shared across the whole cluster

  # Custom node image (e.g. hardened, with agents baked in). It must be built
  # from a CCE base image of the same OS as above. null = CCE's stock image.
  dynamic "extend_params" {
    for_each = var.node_image_id == null ? [] : [var.node_image_id]
    content {
      node_image_id = extend_params.value
    }
  }

  # ===========================================================================
  # Scaling
  # ===========================================================================

  initial_node_count        = each.value.desired_size
  min_node_count            = each.value.min_size
  max_node_count            = each.value.max_size
  scale_enable              = true
  ignore_initial_node_count = true # let the autoscaler own the count

  # ===========================================================================
  # Disks
  # ===========================================================================

  root_volume {
    size       = each.value.boot_volume_size
    volumetype = "GPSSD"
    kms_key_id = var.kms_key_id
  }


  storage {
    selectors {
      name = "cceUse" # CCE system-disk selector — name is fixed by the API
      type = "system"
    }

    groups {
      name           = "vgpaas" # CCE requires exactly "vgpaas" — API rejects any other name
      cce_managed    = true
      selector_names = ["cceUse"]

      virtual_spaces {
        name            = "runtime"
        size            = "90%"
        runtime_lv_type = "linear"
      }
    }
  }

  # ===========================================================================
  # Tags
  # ===========================================================================

  tags = merge(
    var.common_tags,
    { Name = each.key },
  )

  lifecycle {
    # Deprecated spelling of scale_enable: the provider still reads it back as
    # true, so leaving it unset made every plan want to clear it.
    ignore_changes = [scall_enable]

    precondition {
      condition     = length(trimspace(var.evs_kms_agency_id)) > 0
      error_message = "evs_kms_agency_id must be the ID of the IAM-managed EVSAccessKMS agency."
    }
  }
}
