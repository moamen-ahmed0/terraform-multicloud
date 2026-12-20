# ------------------------------------------------------------------
# Database example: inputs
# ------------------------------------------------------------------
variable "region" {
  description = "HuaweiCloud region to deploy resources into (e.g. 'af-north-1' for Africa)."
  type        = string
}

variable "environment" {
  description = "Short environment label used as a naming prefix for all resources (e.g. 'dev', 'test', 'prod')."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block assigned to the VPC (e.g. '192.168.0.0/16'). Used by the Network module and also as the allowed ingress CIDR for RDS security groups."
  type        = string
}
