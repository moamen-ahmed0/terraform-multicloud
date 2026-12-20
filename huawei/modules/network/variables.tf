# ------------------------------------------------------------------
# Network module: inputs
# ------------------------------------------------------------------
variable "environment" {
  description = "Environment name."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "192.168.0.0/16"
}

variable "subnets_file" {
  type        = string
  description = "Path to subnets YAML configuration file."
}

variable "vpn_file" {
  type        = string
  description = "Path to VPN YAML configuration file."
}

variable "vpn_shared_secrets" {
  description = "Pre-shared keys keyed by VPN connection name. A generated backup connection shares its primary connection's PSK unless it has its own key. Omit a key to generate and store it in CSMS (see output vpn_generated_psks)."
  type        = map(string)
  sensitive   = true
  default     = {}
}

variable "subnet_names" {
  description = "Which subnet (a key of the subnets file) to use for each role."
  type = object({
    nat           = optional(string, "nat-subnet")
    vpc_endpoints = optional(string, "devops-subnet")
  })
  default = {}
}

variable "vpn_availability_zones" {
  type        = list(string)
  default     = ["af-north-1a"]
  description = "Availability zones of the VPN gateway. The default is for af-north-1."
}

variable "obs_gateway_service_id" {
  type        = string
  default     = "e3f8c008-090c-45a0-b6e1-220ce89093ff"
  description = "Regional OBS gateway VPC endpoint service ID. The default is for af-north-1."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
