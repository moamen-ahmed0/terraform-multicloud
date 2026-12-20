# ------------------------------------------------------------------
# Cloudflare Tunnel example: inputs
# ------------------------------------------------------------------

variable "profile" {
  type        = string
  description = "AWS CLI profile name"
}

variable "region" {
  type        = string
  description = "AWS region"
}

variable "environment" {
  type        = string
  description = "Environment name"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
}
