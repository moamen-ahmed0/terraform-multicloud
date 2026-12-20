# ------------------------------------------------------------------
# DNS example: inputs
# ------------------------------------------------------------------

variable "environment" {
  description = "Environment name used in resource names and tags."
  type        = string
}
variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
}
variable "region" {
  description = "Huawei Cloud region."
  type        = string
}
