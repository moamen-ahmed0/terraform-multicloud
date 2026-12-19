# ------------------------------------------------------------------
# Cloudflare Tunnel module: Terraform and provider versions
# ------------------------------------------------------------------

terraform {
  required_version = ">= 1.17.3"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 10.0.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.4.2"
    }
  }
}
