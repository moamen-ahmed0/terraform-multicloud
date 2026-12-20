# ------------------------------------------------------------------
# S3 example: example usage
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

module "s3" {
  source = "../"

  environment   = var.environment
  buckets_file  = "${path.module}/buckets.yaml"
  force_destroy = true # test setup only
}
