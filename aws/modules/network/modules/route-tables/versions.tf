# ------------------------------------------------------------------
# Network / Route Tables module: Terraform and provider versions
# ------------------------------------------------------------------

terraform {
  required_version = ">= 1.17.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.75.0"
    }
  }
}
