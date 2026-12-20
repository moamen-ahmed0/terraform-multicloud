# ------------------------------------------------------------------
# Database example: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name (e.g. Staging, Prod)"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "profile" {
  type        = string
  description = "AWS CLI profile."
}

variable "region" {
  type        = string
  description = "AWS region, e.g. \"eu-central-1\"."
}
