# ------------------------------------------------------------------
# OKE module: resources
# ------------------------------------------------------------------

# ==================================================================
# Locals
# ==================================================================

locals {
  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "oke"
  }

  # Governance tags as OCI defined tags under var.tag_namespace when use_defined_tags is true, else none.
  defined_tags = var.use_defined_tags ? { for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v } : {}

  node_pools = yamldecode(file(var.node_pools_file)).node_pools

  # action => cron, or {} when scheduled scaling is off.
  scaling_actions = var.scheduled_scaling.enabled ? {
    down = var.scheduled_scaling.scale_down_cron
    up   = var.scheduled_scaling.scale_up_cron
  } : {}

  # Pools the schedule covers; unset scheduled_scaling.node_pools means all of them.
  scaling_pool_keys = var.scheduled_scaling.enabled ? coalesce(var.scheduled_scaling.node_pools, keys(local.node_pools)) : []

  # Scale-up bounds per pool, keyed by node pool OCID: {"ocid1.nodepool...": {min, max}}.
  scaling_pool_bounds = {
    for key in local.scaling_pool_keys :
    module.oke.worker_pool_ids[key] => {
      min = local.node_pools[key]["min_size"]
      max = local.node_pools[key]["max_size"]
    }
  }
}

# ==================================================================
# KMS Keys
# ==================================================================

resource "oci_kms_key" "oke_cluster" {
  compartment_id      = var.compartment_id
  display_name        = "${local.base_name}-oke-cluster-key"
  management_endpoint = var.vault_management_endpoint
  protection_mode     = "HSM"

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  defined_tags = local.defined_tags
}

resource "oci_kms_key" "oke_worker" {
  compartment_id      = var.compartment_id
  display_name        = "${local.base_name}-oke-worker-key"
  management_endpoint = var.vault_management_endpoint
  protection_mode     = "HSM"

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# Worker Node SSH Key
# ==================================================================

resource "time_rotating" "worker_ssh" {
  rotation_days = var.ssh_key_rotation_days
}

resource "tls_private_key" "worker_ssh" {
  algorithm = "ED25519"

  lifecycle {
    replace_triggered_by = [time_rotating.worker_ssh]
  }
}

resource "oci_vault_secret" "worker_ssh" {
  compartment_id = var.compartment_id
  vault_id       = var.vault_id
  key_id         = oci_kms_key.oke_worker.id
  secret_name    = "${local.base_name}-oke-worker-ssh-key"
  description    = "SSH private key for ${var.environment} OKE worker nodes"

  secret_content {
    content_type = "BASE64"
    content      = base64encode(tls_private_key.worker_ssh.private_key_openssh)
    stage        = "CURRENT"
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# IAM — Defined Tags (used to identify OKE-managed worker instances)
# ==================================================================

resource "oci_identity_tag_namespace" "oke" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-oke-workers" # per environment: tag namespaces are unique in the tenancy
  description    = "Workload classification tags for OKE-managed resources"
  defined_tags   = local.defined_tags
}

resource "oci_identity_tag" "role" {
  tag_namespace_id = oci_identity_tag_namespace.oke.id
  name             = "role"
  description      = "Role of the resource (e.g. oke-worker)"
}

# ==================================================================
# IAM — Dynamic Groups
# ==================================================================

resource "oci_identity_dynamic_group" "oke_cluster" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-oke-cluster"
  description    = "OKE cluster resource principal for ${var.environment}"
  matching_rule  = "ALL {resource.type = 'cluster', resource.compartment.id = '${var.compartment_id}'}"
  defined_tags   = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "oci_identity_dynamic_group" "oke_workers" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-oke-workers"
  description    = "OKE worker node instances for ${var.environment} cluster (must carry the OKE role tag = oke-worker)"
  matching_rule  = "ALL {resource.type = 'instance', resource.compartment.id = '${var.compartment_id}', tag.${oci_identity_tag_namespace.oke.name}.role.value = 'oke-worker'}"
  defined_tags   = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [oci_identity_tag.role]
}

# ==================================================================
# IAM — Policies
# ==================================================================

resource "oci_identity_policy" "oke" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-oke-policies"
  description    = "IAM policies for OKE ${var.environment} (pre-cluster)"
  defined_tags   = local.defined_tags

  statements = [
    # Cluster KMS — encrypts Kubernetes secrets at rest in etcd
    "Allow service blockstorage to use keys in compartment id ${var.compartment_id} where target.key.id = '${oci_kms_key.oke_cluster.id}'",
    "Allow service oke to use key-delegates in compartment id ${var.compartment_id} where target.key.id = '${oci_kms_key.oke_cluster.id}'",
    "Allow any-user to use key-delegates in compartment id ${var.compartment_id} where ALL {request.principal.type = 'cluster', target.key.id = '${oci_kms_key.oke_cluster.id}'}",
    "Allow dynamic-group ${local.base_name}-oke-cluster to use keys in compartment id ${var.compartment_id} where target.key.id = '${oci_kms_key.oke_cluster.id}'",

    # Worker KMS — encrypts boot volumes of worker nodes
    "Allow service blockstorage to use keys in compartment id ${var.compartment_id} where target.key.id = '${oci_kms_key.oke_worker.id}'",
    "Allow service oke to use key-delegates in compartment id ${var.compartment_id} where target.key.id = '${oci_kms_key.oke_worker.id}'",
    "Allow any-user to use key-delegates in compartment id ${var.compartment_id} where ALL {request.principal.type = 'nodepool', target.key.id = '${oci_kms_key.oke_worker.id}'}",

    # Worker nodes joining the cluster
    "Allow dynamic-group ${local.base_name}-oke-workers to {CLUSTER_JOIN} in compartment id ${var.compartment_id}",

    # Cluster managing NSG memberships for worker VNICs
    "Allow any-user to manage network-security-groups in compartment id ${var.compartment_id} where request.principal.type = 'cluster'",
  ]

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    oci_identity_dynamic_group.oke_cluster,
    oci_identity_dynamic_group.oke_workers,
    oci_kms_key.oke_cluster,
    oci_kms_key.oke_worker,
  ]
}

resource "oci_identity_policy" "oke_cluster_autoscaler" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-oke-cluster-autoscaler-policies"
  description    = "IAM policies for Cluster Autoscaler workload identity"
  defined_tags   = local.defined_tags

  statements = [
    "Allow any-user to manage cluster-node-pools in compartment id ${var.compartment_id} where all {request.principal.type = 'workload', request.principal.namespace = 'kube-system', request.principal.service_account = 'cluster-autoscaler', request.principal.cluster_id = '${module.oke.cluster_id}'}",
    "Allow any-user to manage instance-family in compartment id ${var.compartment_id} where all {request.principal.type = 'workload', request.principal.namespace = 'kube-system', request.principal.service_account = 'cluster-autoscaler', request.principal.cluster_id = '${module.oke.cluster_id}'}",
    "Allow any-user to use subnets in compartment id ${var.compartment_id} where all {request.principal.type = 'workload', request.principal.namespace = 'kube-system', request.principal.service_account = 'cluster-autoscaler', request.principal.cluster_id = '${module.oke.cluster_id}'}",
    "Allow any-user to read virtual-network-family in compartment id ${var.compartment_id} where all {request.principal.type = 'workload', request.principal.namespace = 'kube-system', request.principal.service_account = 'cluster-autoscaler', request.principal.cluster_id = '${module.oke.cluster_id}'}",
    "Allow any-user to use vnics in compartment id ${var.compartment_id} where all {request.principal.type = 'workload', request.principal.namespace = 'kube-system', request.principal.service_account = 'cluster-autoscaler', request.principal.cluster_id = '${module.oke.cluster_id}'}",
    "Allow any-user to inspect compartments in compartment id ${var.compartment_id} where all {request.principal.type = 'workload', request.principal.namespace = 'kube-system', request.principal.service_account = 'cluster-autoscaler', request.principal.cluster_id = '${module.oke.cluster_id}'}",
  ]

  lifecycle {
    create_before_destroy = true
  }
}

resource "oci_identity_policy" "oke_external_secrets" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-oke-external-secrets-policy"
  description    = "External Secrets workload identity — read OCI Vault secrets"

  statements = [
    "Allow any-user to read secret-family in compartment id ${var.compartment_id} where all {request.principal.type = 'workload', request.principal.namespace = 'external-secrets', request.principal.service_account = 'external-secrets', request.principal.cluster_id = '${module.oke.cluster_id}'}",
    "Allow any-user to read vaults in compartment id ${var.compartment_id} where all {request.principal.type = 'workload', request.principal.namespace = 'external-secrets', request.principal.service_account = 'external-secrets', request.principal.cluster_id = '${module.oke.cluster_id}'}",
  ]

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# OKE Cluster
# ==================================================================

module "oke" {
  source  = "oracle-terraform-modules/oke/oci"
  version = "5.5.4"

  providers = {
    oci      = oci
    oci.home = oci.home
  }

  # ======================================================================
  # Identity & scope
  # ======================================================================
  cluster_name       = "${local.base_name}-oke-cluster"
  compartment_id     = var.compartment_id
  region             = var.region
  kubernetes_version = var.kubernetes_version
  ssh_public_key     = tls_private_key.worker_ssh.public_key_openssh

  # Worker nodes are compute instances, so they carry ResourceType=compute.
  defined_tags = {
    cluster    = local.defined_tags
    workers    = merge(local.defined_tags, var.use_defined_tags ? { "${var.tag_namespace}.ResourceType" = "compute" } : {})
    network    = local.defined_tags
    service_lb = local.defined_tags
  }

  # ======================================================================
  # Cluster
  # ======================================================================
  cluster_type = "enhanced" # OKE cluster with enhanced features (e.g. native VCN networking, flexible worker node shapes, cluster autoscaler addon).
  cni_type     = "npn"      # VCN-native pod networking (each pod gets an IP in the VCN)

  # ======================================================================
  # Network (existing VCN / subnets)
  # ======================================================================
  create_vcn              = false
  vcn_id                  = var.vcn_id
  load_balancers          = "both"
  preferred_load_balancer = "internal"

  subnets = {
    cp      = { create = "never", id = var.subnet_ids[var.subnet_names.cp] }
    workers = { create = "never", id = var.subnet_ids[var.subnet_names.workers] }
    pods    = { create = "never", id = var.subnet_ids[var.subnet_names.pods] }
    pub_lb  = { create = "never", id = var.subnet_ids[var.subnet_names.public_lb] }
    int_lb  = { create = "never", id = var.subnet_ids[var.subnet_names.internal_lb] }
  }

  # ======================================================================
  # NSGs
  # ======================================================================
  nsgs = {
    cp       = { create = "always" }
    workers  = { create = "always" }
    pods     = { create = "always" }
    pub_lb   = { create = "always" }
    int_lb   = { create = "always" }
    operator = { create = "never" }
    bastion  = { create = "never" }
  }

  # ======================================================================
  # Additional NSG rules
  # ======================================================================
  allow_rules_cp          = {}
  allow_rules_workers     = {}
  allow_rules_pods        = {}
  allow_rules_public_lb   = {}
  allow_rules_internal_lb = {}

  # ======================================================================
  # Control plane (private endpoint — reach via WARP)
  # ======================================================================
  control_plane_is_public           = false
  assign_public_ip_to_control_plane = false
  control_plane_allowed_cidrs       = var.vcn_cidrs # VCN + WARP (WARP assigns IPs from the VCN CIDR)

  # ======================================================================
  # KMS
  # ======================================================================
  cluster_kms_key_id                    = oci_kms_key.oke_cluster.id # encrypts Kubernetes secrets
  worker_volume_kms_key_id              = oci_kms_key.oke_worker.id  # encrypts worker boot volumes
  worker_legacy_imds_endpoints_disabled = true

  # ======================================================================
  # IAM — managed internally; OKE module IAM creation disabled.
  # ======================================================================
  create_iam_resources         = false
  create_iam_autoscaler_policy = "never"
  create_iam_kms_policy        = "always" # not used, but to fix oke terraform module bug
  create_iam_operator_policy   = "never"
  create_iam_worker_policy     = "never"
  create_iam_defined_tags      = false
  create_iam_tag_namespace     = false

  # ======================================================================
  # OIDC / Bastion / Operator
  # ======================================================================
  oidc_discovery_enabled = true  # Expose OIDC discovery URL so pods can use workload identity (service accounts → OCI IAM).
  create_operator        = false # kubectl box. Runs cluster commands.
  create_bastion         = false # SSH gateway. Just lets you get inside the VCN.

  # ======================================================================
  # Cluster addons
  # ======================================================================
  cluster_addons = {
    # Cluster DNS — resolves Service names to ClusterIPs.
    CoreDNS = {
      override_existing                = true
      remove_addon_resources_on_delete = true
      version                          = var.addon_versions.CoreDNS
    }
    # Node-level network proxy for Services (iptables/IPVS rules). Defaults to the cluster version.
    KubeProxy = {
      override_existing                = true
      remove_addon_resources_on_delete = true
      version                          = coalesce(var.addon_versions.KubeProxy, var.kubernetes_version)
    }
    # CNI plugin: each pod gets a real VCN IP from the pods subnet.
    OciVcnIpNative = {
      override_existing                = true
      remove_addon_resources_on_delete = true
      version                          = var.addon_versions.OciVcnIpNative
    }
    # Issues and rotates TLS certs for pods (Let's Encrypt, internal CA).
    CertManager = {
      override_existing                = true
      remove_addon_resources_on_delete = true
      version                          = var.addon_versions.CertManager
      configurations = [
        { key = "nodeSelectors", value = jsonencode({ scope = "devops" }) },
      ]
    }
    # Metrics Server — provides CPU/mem metrics for kubectl top, HPA, VPA.
    KubernetesMetricsServer = {
      override_existing                = true
      remove_addon_resources_on_delete = true
      version                          = var.addon_versions.KubernetesMetricsServer
      configurations = [
        { key = "nodeSelectors", value = jsonencode({ scope = "devops" }) },
      ]
    }
  }

  # ======================================================================
  # Worker pools
  # ======================================================================
  worker_pool_mode         = "node-pool"       # use node pools for worker nodes
  worker_block_volume_type = "paravirtualized" # simpler disk attach via hypervisor, no extra software on nodes. See ADR 0005.

  worker_pools = {
    for key, value in local.node_pools :
    key => {
      description = "${local.base_name}-${key}-pool"
      mode        = "node-pool"
      size        = value["desired_size"]
      min_size    = value["min_size"]
      max_size    = value["max_size"]
      shape       = value["instance_type"]
      ocpus       = value["ocpus"]
      memory      = value["memory"]
      subnet_id   = var.subnet_ids[value["subnet"]]

      node_labels = {
        scope       = key
        environment = var.environment
      }

      # autoscaling
      autoscale                = true  # enable auto scaling
      allow_autoscaler         = false # IAM is managed outside
      ignore_initial_pool_size = true  # let autoscaler set node count, not Terraform

      # image
      image_type              = "oke" # use OKE default OS image
      worker_image_os_version = "8"   # Oracle Linux version

      # boot volume
      boot_volume_size        = coalesce(value["boot_volume_size"], var.boot_volume_size_gb) # per-pool override, else global default
      boot_volume_vpus_per_gb = 10                                                           # disk performance
      disable_block_volume    = true                                                         # no extra disk

      # security
      pv_transit_encryption          = true # encrypt data in transit
      legacy_imds_endpoints_disabled = true # disable old metadata API
      allow_worker_ssh_access        = true # SSH via key in Vault secret (private subnet only, reach via WARP)

      # network hardening
      allow_pod_internet_access    = false          # pods no internet
      allow_worker_internet_access = false          # nodes no internet
      services_cidr                = "10.96.0.0/16" # Kubernetes ClusterIP range

      # pods per node
      max_pods_per_node = 31

      # node cycling — zero-downtime rolling replacement on pool definition changes
      node_cycling_enabled         = true         # auto-replace nodes on shape/image/k8s version changes
      node_cycling_max_surge       = "30%"        # add 30% extra capacity during cycling, scales with pool size
      node_cycling_max_unavailable = 0            # never take a node down before replacement is ready
      node_cycling_mode            = ["instance"] # replace whole instance (required for shape changes)

      # node eviction (drain) during cycling/termination
      eviction_grace_duration = 300  # 5 min graceful pod drain before action
      force_node_action       = true # force-terminate the node after the grace window

      # Merged on top of the `workers` defined_tags above by the upstream module.
      #   <oke tag namespace>.role — lets the oke_workers dynamic group match these instances.
      #   NodePool         — cost-tracking key, gives per-pool OKE spend in cost reports.
      defined_tags = merge(
        {
          "${oci_identity_tag_namespace.oke.name}.${oci_identity_tag.role.name}" = "oke-worker"
        },
        var.use_defined_tags ? { "${var.tag_namespace}.NodePool" = key } : {},
      )
    }
  }
}

# ==================================================================
# Delay — wait for cluster and node pools to stabilise
# ==================================================================

resource "time_sleep" "wait_for_cluster" {
  create_duration = "30s"
  depends_on      = [module.oke]
}

# ==================================================================
# OKE Cluster Autoscaler addon
# ==================================================================

resource "oci_containerengine_addon" "cluster_autoscaler" {

  addon_name                       = "ClusterAutoscaler"
  cluster_id                       = module.oke.cluster_id
  remove_addon_resources_on_delete = true
  version                          = var.addon_versions.ClusterAutoscaler

  configurations {
    key   = "authType"
    value = "workload"
  }

  configurations {
    key   = "nodeSelectors"
    value = jsonencode({ scope = "devops" })
  }

  configurations {
    key = "nodes"
    value = join(",", [
      for pool_key, pool in local.node_pools :
      "${pool.min_size}:${pool.max_size}:${module.oke.worker_pool_ids[pool_key]}"
    ])
  }

  timeouts {
    create = "30m"
  }

  depends_on = [
    time_sleep.wait_for_cluster,
    oci_identity_policy.oke_cluster_autoscaler,
  ]

  lifecycle {
    # Prevents Terraform from overwriting the scaler’s nodes changes.
    ignore_changes = [configurations]
  }
}

# ==================================================================
# Scheduled worker scaling — see ADR 0006
#
#   cron --> function --> autoscaler bounds, then node pool size
#     down  ->  0:0:<pool>          ->  size 0
#     up    ->  <min>:<max>:<pool>  ->  size <min>
# ==================================================================

# Functions App is a container/environment that holds your OCI Functions (Functions: scale-down, scale-up)
resource "oci_functions_application" "node_pool_scaler" {
  count = var.scheduled_scaling.enabled ? 1 : 0

  compartment_id = var.compartment_id
  display_name   = "${local.base_name}-oke-node-pool-scaler"
  subnet_ids     = [var.subnet_ids[var.scheduled_scaling.subnet]]
  defined_tags   = local.defined_tags
}

# OCI Function creates the actual executable Function inside a Functions Application.
resource "oci_functions_function" "node_pool_scaler" {
  for_each = local.scaling_actions

  application_id     = oci_functions_application.node_pool_scaler[0].id
  display_name       = "${local.base_name}-oke-scale-${each.key}"
  image              = var.scheduled_scaling.image
  memory_in_mbs      = 256
  timeout_in_seconds = 120
  defined_tags       = local.defined_tags

  # config passes environment variables (key/value) into the OCI Function, e.g. SCALE_ACTION=down
  config = {
    SCALE_ACTION     = each.key
    OKE_CLUSTER_ID   = module.oke.cluster_id
    ADDON_NAME       = "ClusterAutoscaler"
    NODE_POOL_BOUNDS = jsonencode(local.scaling_pool_bounds) # converts that Terraform map into a JSON string, because OCI Function environment variables only accept strings.
  }

  depends_on = [oci_containerengine_addon.cluster_autoscaler]
}

# Creates an OCI schedule that triggers the scale-up/down Function at the configured time.
resource "oci_resource_scheduler_schedule" "node_pool_scaler" {
  for_each = local.scaling_actions

  compartment_id = var.compartment_id
  display_name   = "${local.base_name}-oke-scale-${each.key}"

  action             = "START_RESOURCE"
  recurrence_type    = "CRON"
  recurrence_details = each.value # e.g. "0 17 * * *" for scale-down, "0 5 * * *" for scale-up
  defined_tags       = local.defined_tags

  resources {
    id = oci_functions_function.node_pool_scaler[each.key].id
  }
}

resource "oci_identity_policy" "oke_node_pool_scaler" {
  count = var.scheduled_scaling.enabled ? 1 : 0

  compartment_id = var.compartment_id
  name           = "${local.base_name}-oke-node-pool-scaler-policies"
  description    = "IAM policies for the scheduled OKE worker scaling functions"
  defined_tags   = local.defined_tags

  # Gives each scaler function the permissions needed to resize node pools, and allows the scheduler to invoke the function.
  statements = flatten([
    for key, fn in oci_functions_function.node_pool_scaler : concat(
      [
        "Allow any-user to manage cluster-family in compartment id ${var.compartment_id} where all {request.principal.type = 'fnfunc', request.principal.id = '${fn.id}'}",
        "Allow any-user to manage instance-family in compartment id ${var.compartment_id} where all {request.principal.type = 'fnfunc', request.principal.id = '${fn.id}'}",
        "Allow any-user to use subnets in compartment id ${var.compartment_id} where all {request.principal.type = 'fnfunc', request.principal.id = '${fn.id}'}",
        "Allow any-user to read virtual-network-family in compartment id ${var.compartment_id} where all {request.principal.type = 'fnfunc', request.principal.id = '${fn.id}'}",
        "Allow any-user to use vnics in compartment id ${var.compartment_id} where all {request.principal.type = 'fnfunc', request.principal.id = '${fn.id}'}",
        "Allow any-user to inspect compartments in compartment id ${var.compartment_id} where all {request.principal.type = 'fnfunc', request.principal.id = '${fn.id}'}",
      ],
      ["Allow any-user to use functions-family in compartment id ${var.compartment_id} where all {request.principal.type = 'resourceschedule', request.principal.id = '${oci_resource_scheduler_schedule.node_pool_scaler[key].id}'}"],
    )
  ])

  lifecycle {
    create_before_destroy = true
  }
}
