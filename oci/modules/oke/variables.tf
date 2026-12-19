# ------------------------------------------------------------------
# OKE module: inputs
# ------------------------------------------------------------------

variable "region" {
  type        = string
  description = "The region to create the resources in"
}

variable "environment" {
  type        = string
  description = "The environment to create the resources in"
}

variable "compartment_id" {
  type        = string
  description = "The OCID of the compartment to create the resources in"
}

variable "vcn_id" {
  type        = string
  description = "Existing VCN OCID where OKE cluster will be created."
}

variable "vcn_cidrs" {
  type        = list(string)
  description = "VCN CIDR blocks. Used for control_plane_allowed_cidrs (private endpoint access)."
}

variable "subnet_ids" {
  type        = map(string)
  description = "Map of subnet name to subnet OCID from network-module outputs."
}

variable "vault_management_endpoint" {
  type        = string
  description = "KMS vault management endpoint used to create OKE encryption keys."
}

variable "vault_id" {
  type        = string
  description = "OCID of the KMS vault where the worker-node SSH private key secret is stored."
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version for OKE cluster and node pools"
}

variable "addon_versions" {
  description = "Pinned OKE add-on versions. Override per environment to roll a new version through staging before prod. KubeProxy defaults to kubernetes_version and must match it."

  type = object({
    KubeProxy               = optional(string) # null = kubernetes_version
    CoreDNS                 = optional(string, "v1.12.2-fips-4")
    OciVcnIpNative          = optional(string, "v3.2.0")
    CertManager             = optional(string, "v1.20.3")
    KubernetesMetricsServer = optional(string, "v0.8.0+260417")
    ClusterAutoscaler       = optional(string, "v1.34.3")
  })

  default = {}
}

variable "boot_volume_size_gb" {
  type        = number
  description = "Boot volume size in GB for instance-pool workers."
  default     = 50

  validation {
    condition     = var.boot_volume_size_gb >= 50 && var.boot_volume_size_gb <= 32768
    error_message = "boot_volume_size_gb must be between 50 and 32768 GB for OCI boot volumes."
  }
}

variable "ssh_key_rotation_days" {
  type        = number
  description = "Rotate the worker-node SSH keypair after this many days. Existing nodes keep the old key until cycled; node cycling rolls them onto the new key. Changing this value also rotates the key immediately."
  default     = 90

  validation {
    condition     = var.ssh_key_rotation_days >= 1
    error_message = "ssh_key_rotation_days must be at least 1."
  }
}

variable "node_pools_file" {
  type        = string
  description = "Path to a YAML file with a top-level `node_pools:` map. Each entry is a node pool keyed by name (also used as the `scope` node label) with: desired_size, min_size, max_size, instance_type, ocpus, memory, subnet (must match a key in var.subnet_ids), and optional boot_volume_size (overrides var.boot_volume_size_gb for that pool)."
}

variable "use_defined_tags" {
  type        = bool
  default     = false
  description = "When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way."
}

variable "scheduled_scaling" {
  description = <<-EOT
    Send the worker nodes to sleep outside working hours. A schedule invokes a function that sets the autoscaler bounds to 0:0 and the node pool size to 0, then restores both in the morning.

    Fields:
      enabled         : create the functions and schedules. Off by default.
      image           : OCIR image for the scaler function, built by scripts/build-node-pool-scaler.sh. Required when enabled.
      subnet          : subnet the function runs in; a key of var.subnet_ids. Any private subnet with egress to OCIR and the OCI API works.
      node_pools      : pool names (keys of node_pools_file) to schedule. Unset means every pool, new ones included.
      scale_down_cron : when to sleep. Defaults to 17:00 UTC = 20:00 Africa/Cairo.
      scale_up_cron   : when to wake. Defaults to 05:00 UTC = 08:00 Africa/Cairo.
  EOT

  type = object({
    enabled         = optional(bool, false)
    image           = optional(string)
    subnet          = optional(string, "devops-subnet")
    node_pools      = optional(list(string))
    scale_down_cron = optional(string, "0 17 * * *") # 17:00 UTC = 20:00 Africa/Cairo
    scale_up_cron   = optional(string, "0 5 * * *")  # 05:00 UTC = 08:00 Africa/Cairo
  })

  default = {}

  validation {
    condition     = !var.scheduled_scaling.enabled || var.scheduled_scaling.image != null
    error_message = "scheduled_scaling.image is required when scheduled_scaling.enabled is true. Build it with scripts/build-node-pool-scaler.sh."
  }
}

variable "tag_namespace" {
  type        = string
  default     = "governance"
  description = "Name of the governance tag namespace created by the tagging module. Used when use_defined_tags is true."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}

variable "subnet_names" {
  description = "Which subnet (a key of subnet_ids) to use for each OKE role."
  type = object({
    cp          = optional(string, "cp-subnet")
    workers     = optional(string, "workload-subnet")
    pods        = optional(string, "pods-subnet")
    public_lb   = optional(string, "public-lb-subnet")
    internal_lb = optional(string, "internal-lb-subnet")
  })
  default = {}
}
