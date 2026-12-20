# ------------------------------------------------------------------
# Network example: inputs
# ------------------------------------------------------------------
variable "region" {
  description = "Huawei Cloud region"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g. dev, test, prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "vpn_shared_secrets" {
  description = "Pre-shared keys keyed by VPN connection name. A generated backup connection shares its primary connection's PSK unless it has its own key. Omit a key to generate it automatically."
  type        = map(string)
  sensitive   = true
  default     = {}
}
