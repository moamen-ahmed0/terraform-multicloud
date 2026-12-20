# ------------------------------------------------------------------
# CCE / Node Pool module: Terraform and provider versions
# ------------------------------------------------------------------
terraform {
  required_version = ">= 1.17.3"

  # Module-level constraints are ranges, never exact pins: Terraform intersects
  # these across every module in a configuration, so an exact pin here forces it
  # on all consumers. Root modules (example/, live stacks) do the pinning and
  # record resolved versions in .terraform.lock.hcl.

  required_providers {
    huaweicloud = {
      source  = "huaweicloud/huaweicloud"
      version = ">= 1.101.0"
    }
  }
}
