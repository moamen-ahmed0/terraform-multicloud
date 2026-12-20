# ------------------------------------------------------------------
# IAM example: inputs
# ------------------------------------------------------------------
variable "environment" {
  description = "Environment name used in resource naming and tags."
  type        = string
}

variable "region" {
  description = "Huawei Cloud region, e."
  type        = string
}
