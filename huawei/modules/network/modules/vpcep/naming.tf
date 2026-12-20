# ------------------------------------------------------------------
# Network / VPC Endpoints module: resource names
# ------------------------------------------------------------------
# Resource names start with "<name_prefix>-<environment>",
# or just "<environment>" when name_prefix is not set.
locals {
  base_name = join("-", compact([var.name_prefix, var.environment]))
}
