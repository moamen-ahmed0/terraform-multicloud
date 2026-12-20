# ------------------------------------------------------------------
# CCE module: inputs
# ------------------------------------------------------------------
variable "region" {
  description = "Huawei Cloud region used for CCE resources and EVS KMS authorization."
  type        = string
}

variable "evs_kms_agency_id" {
  description = "ID of the EVSAccessKMS agency created by the IAM module. Pass module.iam.agency_ids[\"evs-kms\"] to ensure the agency exists before encrypted node pools are created."
  type        = string
}

variable "environment" {
  description = "The environment name (e.g., dev, demo, prod)."
  type        = string
  default     = ""
}

variable "cce_yaml_path" {
  description = "Path to the YAML configuration file containing CCE cluster and node pool specifications."
  type        = string
  default     = ""
}

variable "vpc_id" {
  description = "The VPC ID where the CCE cluster will be created."
  type        = string
}

variable "subnet_ids" {
  type        = map(string)
  description = "Map of subnet name → subnet ID, as produced by the Network module (module.Network.subnet_ids). Each RDS instance references a subnet by name via its YAML 'subnet_name' key."
  default     = null
}

variable "subnet_cidrs" {
  type        = map(string)
  description = "List of subnet CIDRs for the CCE cluster."
  default     = {}
}

variable "pod_identities" {
  description = <<-EOT
    Pod Identity: give ONE service account temporary Huawei Cloud keys, with no access key stored anywhere.
    For each entry the module makes an agency with `roles` and links it to the service account.
    Only pods running as that service account get these rights: not other pods, not the node.
    The pods also need the label pod-identity.cce.io/injection: "on" (on the pod or its namespace).
  EOT
  type = map(object({
    namespace       = string
    service_account = string
    roles           = list(string) # Huawei IAM role names, for example ["OBS ReadOnlyAccess"]
  }))
  default = {}
}

variable "enable_public_endpoint" {
  type        = bool
  description = "Bind an EIP to the kube-apiserver so kubectl works from outside the VPC. Set false for a private-only API server."
  default     = true
}

variable "node_image_id" {
  type        = string
  description = "Custom node image for every node pool: a private image built from a CCE base image of the same OS (Huawei Cloud EulerOS 2.0). null keeps CCE's stock image. Applies to nodes created after the change."
  default     = null

  validation {
    condition     = var.node_image_id == null || can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.node_image_id))
    error_message = "node_image_id must be null or a Huawei image ID (UUID)."
  }
}

variable "subnet_names" {
  description = "Which subnet (a key of subnet_ids) to use for each CCE role."
  type = object({
    cp   = optional(string, "cp-subnet")
    pods = optional(string, "pods-subnet")
  })
  default = {}
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
