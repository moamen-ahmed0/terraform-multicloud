# ------------------------------------------------------------------
# Cloudflare Tunnel example: outputs
# ------------------------------------------------------------------
output "cloudflare_connector" {
  description = "Created Cloudflare Tunnel connector details."
  value = {
    instance_id                         = module.cloudflare_tunnel.instance_id
    instance_name                       = module.cloudflare_tunnel.instance_name
    private_ip                          = module.cloudflare_tunnel.private_ip
    security_group_id                   = module.cloudflare_tunnel.security_group_id
    ssh_keypair_name                    = module.cloudflare_tunnel.ssh_keypair_name
    ecs_agency_name                     = module.cloudflare_tunnel.ecs_agency_name
    cloudflare_tunnel_token_secret_name = module.cloudflare_tunnel.cloudflare_tunnel_token_secret_name
    ssh_private_key_secret_name         = module.cloudflare_tunnel.ssh_private_key_secret_name
  }
}
