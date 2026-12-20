# ------------------------------------------------------------------
# OBS module: inputs
# ------------------------------------------------------------------
variable "buckets_yaml" {
  description = "Path to the YAML file containing bucket definitions."
  type        = string
}


variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "HuaweiCloud region"
  type        = string
}
