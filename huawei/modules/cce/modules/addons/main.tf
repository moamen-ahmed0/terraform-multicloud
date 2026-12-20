# ------------------------------------------------------------------
# CCE / Add-ons module: resources
# ------------------------------------------------------------------

# ==================================================================
# Cluster Autoscaler
# ==================================================================
# CoreDNS and Everest ship with the cluster; only the autoscaler is added.

# tenant_id for the autoscaler config.
data "huaweicloud_identity_projects" "this" {
  name = var.region
}

data "huaweicloud_cce_addon_template" "autoscaler" {
  cluster_id = var.cluster_id
  name       = "autoscaler"
  version    = "1.35.8" # matches cluster_version in modules/cluster
}

data "huaweicloud_cce_addon_template" "dew_provider" {
  cluster_id = var.cluster_id
  name       = "dew-provider"
  version    = var.dew_provider_version
}

data "huaweicloud_cce_addon_template" "metrics_server" {
  cluster_id = var.cluster_id
  name       = "metrics-server"
  version    = var.metrics_server_version
}

locals {
  autoscaler_spec     = jsondecode(data.huaweicloud_cce_addon_template.autoscaler.spec)
  dew_provider_spec   = jsondecode(data.huaweicloud_cce_addon_template.dew_provider.spec)
  metrics_server_spec = jsondecode(data.huaweicloud_cce_addon_template.metrics_server.spec)

  # scale-down knobs are hardcoded rather than exposed as variables.
  autoscaler_custom = merge(
    local.autoscaler_spec.parameters.custom,
    {
      cluster_id                        = var.cluster_id
      tenant_id                         = data.huaweicloud_identity_projects.this.projects[0].id
      scaleDownEnabled                  = true
      scaleDownUnneededTime             = 10   # minutes idle before removal
      scaleDownUtilizationThreshold     = 0.5  # idle below this fraction
      skipNodesWithCustomControllerPods = true # false lets one bare pod pin a node
    }
  )
}

resource "huaweicloud_cce_addon" "autoscaler" {
  cluster_id    = var.cluster_id
  template_name = "autoscaler"
  version       = "1.35.8"

  values {
    basic_json  = jsonencode(local.autoscaler_spec.basic)
    custom_json = jsonencode(local.autoscaler_custom)
  }
}

# CCE Secrets Manager for DEW mounts CSMS secrets into pods through the
# secrets-store CSI driver and the Huawei CCE provider.
resource "huaweicloud_cce_addon" "dew_provider" {
  cluster_id    = var.cluster_id
  template_name = "dew-provider"
  version       = var.dew_provider_version

  values {
    basic_json = jsonencode(local.dew_provider_spec.basic)
    custom_json = jsonencode(merge(
      try(local.dew_provider_spec.parameters.custom, {}),
      {
        rotation_poll_interval = "2m"
      }
    ))
  }
}

# Provides the Kubernetes Metrics API for kubectl top and resource-based HPA.
resource "huaweicloud_cce_addon" "metrics_server" {
  cluster_id    = var.cluster_id
  template_name = "metrics-server"
  version       = var.metrics_server_version

  values {
    basic_json  = jsonencode(local.metrics_server_spec.basic)
    custom_json = jsonencode(try(local.metrics_server_spec.parameters.custom, {}))
  }
}
