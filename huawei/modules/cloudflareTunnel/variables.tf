# ------------------------------------------------------------------
# Cloudflare Tunnel module: inputs
# ------------------------------------------------------------------
variable "environment" {
  type        = string
  description = "Environment prefix used in resource names."

  validation {
    condition     = length(trimspace(var.environment)) > 0
    error_message = "environment must not be empty."
  }
}

variable "region" {
  type        = string
  description = "Huawei Cloud region containing the CSMS secret and ECS instance."
  default     = "af-north-1"
}

variable "evs_kms_agency_id" {
  type        = string
  description = "ID of the EVSAccessKMS agency created by the IAM module. Pass module.iam.agency_ids[\"evs-kms\"] to ensure the agency exists before the encrypted connector disk is created."
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC returned by the Network module."
}

variable "subnet_id" {
  type        = string
  description = "ID of the private subnet used by the connector ECS instance."
}

variable "ssh_cidrs" {
  type        = list(string)
  description = "IPv4 CIDRs allowed to connect to SSH. Leave empty to disable SSH ingress."
  default     = []

  validation {
    condition     = alltrue([for cidr in var.ssh_cidrs : can(cidrnetmask(cidr))])
    error_message = "Every ssh_cidrs entry must be a valid IPv4 CIDR."
  }
}

variable "image_id" {
  type        = string
  description = "Image ID for the connector (Huawei Cloud EulerOS 2.0). The default is for af-north-1; image IDs differ per region. Changing it rebuilds the connector."
  default     = "3d423336-c471-441e-99f7-fab580450739"

  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.image_id))
    error_message = "image_id must be an image ID (UUID)."
  }
}

variable "wazuh_manager" {
  type        = string
  description = "Wazuh manager address the connector's agent enrolls with, for example wazuh.example.com in production. Leave empty to install no Wazuh agent."
  default     = ""
}

variable "wazuh_agent_version" {
  type        = string
  description = "Wazuh agent version (4.x.y). It must not be newer than the manager."
  default     = "4.14.6"

  validation {
    condition     = can(regex("^4\\.[0-9]+\\.[0-9]+$", var.wazuh_agent_version))
    error_message = "wazuh_agent_version must look like 4.x.y."
  }
}

variable "install_hss_agent" {
  type        = bool
  description = "Install the Huawei HSS agent (hostguard) on the connector at first boot. Off by default; production turns it on."
  default     = false
}

variable "availability_zone" {
  type        = string
  default     = "af-north-1a"
  description = "Availability zone of the tunnel VM. The default is for af-north-1."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
