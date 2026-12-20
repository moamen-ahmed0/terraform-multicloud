# ------------------------------------------------------------------
# IAM example: example usage
# ------------------------------------------------------------------

terraform {
  required_version = "1.17.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  region  = var.region
  profile = var.profile
}

module "iam" {
  source = "../"

  environment = var.environment

  # Test credentials — let the secret names be reused right after a destroy
  secret_recovery_window_days = 0

  # Groups, users, roles and policies; its documents live in ./policies next to it
  iam_file = "${path.module}/iam.yaml"
}
