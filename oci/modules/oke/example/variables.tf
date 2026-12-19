# ------------------------------------------------------------------
# OKE example: inputs
# ------------------------------------------------------------------

variable "profile" {
  type = string
}

variable "region" {
  type = string
}

variable "environment" {
  type = string
}

variable "compartment_id" {
  type = string
}

variable "vcn_cidrs" {
  type = list(string)
}

variable "kubernetes_version" {
  type = string
}

variable "addon_versions" {
  type    = map(string) # unset add-ons keep the module's pinned defaults
  default = {}
}

variable "node_pool_scaler_image" {
  type    = string
  default = null
}

variable "boot_volume_size_gb" {
  type    = number
  default = 50

  validation {
    condition     = var.boot_volume_size_gb >= 50 && var.boot_volume_size_gb <= 32768
    error_message = "boot_volume_size_gb must be between 50 and 32768 GB for OCI boot volumes."
  }
}
