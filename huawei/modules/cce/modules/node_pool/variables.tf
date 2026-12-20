# ------------------------------------------------------------------
# CCE / Node Pool module: inputs
# ------------------------------------------------------------------
variable "node_pools" {
  description = "Map of node pool configurations keyed by pool name."
  type = map(object({
    name             = string
    desired_size     = number
    min_size         = number
    max_size         = number
    instance_type    = string
    subnet_id        = string
    boot_volume_size = number
  }))
  default = {}
}

variable "cluster_id" {
  description = "ID of the CCE cluster the pools belong to."
  type        = string
}

variable "key_pair" {
  description = "SSH key pair name shared by all node pools in the cluster."
  type        = string
}

variable "kms_key_id" {
  description = "KMS key ID used to encrypt node-pool volumes."
  type        = string
}

variable "evs_kms_agency_id" {
  description = "ID of the IAM-managed EVSAccessKMS agency required before creating KMS-encrypted EVS volumes."
  type        = string
}

variable "common_tags" {
  description = "Shared tags applied to every node pool. Each pool merges in its own Name tag."
  type        = map(string)
  default     = {}
}

variable "node_image_id" {
  description = "Custom node image (private image from a CCE base image of the same OS) for every pool. null keeps CCE's stock image."
  type        = string
  default     = null
}
