# ------------------------------------------------------------------
# Cloudflare Tunnel example: inputs
# ------------------------------------------------------------------
variable "region" {
  type        = string
  description = "Huawei Cloud region."
  default     = "af-north-1"
}

variable "environment" {
  type        = string
  description = "Environment prefix."
  default     = "dev"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR used by the example Network module."
  default     = "192.168.0.0/16"
}

variable "ssh_cidrs" {
  type        = list(string)
  description = "CIDRs allowed to SSH to the private connector."
  default     = []
}
