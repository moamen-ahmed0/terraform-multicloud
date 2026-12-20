# ------------------------------------------------------------------
# Cloudflare Tunnel example: outputs
# ------------------------------------------------------------------

output "instance_id" {
  description = "Connector instance ID (aws ssm start-session --target <id>)"
  value       = module.cloudflare_tunnel.instance_id
}

output "token_secret_name" {
  description = "Put the Cloudflare Tunnel token in this secret"
  value       = module.cloudflare_tunnel.token_secret_name
}
