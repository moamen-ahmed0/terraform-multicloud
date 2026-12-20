# ------------------------------------------------------------------
# IAM example: inputs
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
