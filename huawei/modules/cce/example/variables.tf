# ------------------------------------------------------------------
# CCE example: inputs
# ------------------------------------------------------------------
variable "region" {
  description = "HuaweiCloud region to deploy resources into."
  type        = string
  default     = "af-north-1"
}

variable "environment" {
  description = "Short environment label used as a naming prefix."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block assigned to the VPC."
  type        = string
  default     = "192.168.0.0/16"
}
