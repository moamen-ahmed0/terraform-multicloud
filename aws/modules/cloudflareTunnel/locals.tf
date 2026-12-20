# ------------------------------------------------------------------
# Cloudflare Tunnel module: local values
# ------------------------------------------------------------------

locals {
  name = "${lower(local.base_name)}-cloudflare-tunnel"

  token_placeholder = "PENDING_CLOUDFLARE_TUNNEL_TOKEN"

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "cloudflareTunnel"
    Team        = "platform-infrastructure"
  }

  user_data = templatefile("${path.module}/templates/user-data.sh.tftpl", {
    region            = data.aws_region.current.region
    secret_id         = aws_secretsmanager_secret.token.arn
    token_placeholder = local.token_placeholder
  })
}
