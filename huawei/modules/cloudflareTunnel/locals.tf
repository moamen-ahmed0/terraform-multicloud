# ------------------------------------------------------------------
# Cloudflare Tunnel module: local values
# ------------------------------------------------------------------
locals {
  name = "${lower(local.base_name)}-cloudflare-tunnel"

  availability_zone = var.availability_zone

  cloudflare_tunnel_token_placeholder = "PENDING_CLOUDFLARE_TUNNEL_TOKEN"

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "cloudflareTunnel"
    Team        = "platform-infrastructure"
  }

  cloud_init = templatefile("${path.module}/templates/cloud-init.sh.tftpl", {
    csms_region       = var.region
    csms_secret_name  = huaweicloud_csms_secret.cloudflare_tunnel_token.name
    token_placeholder = local.cloudflare_tunnel_token_placeholder

    wazuh_manager       = var.wazuh_manager
    wazuh_agent_version = var.wazuh_agent_version
    install_hss_agent   = var.install_hss_agent
  })
}
