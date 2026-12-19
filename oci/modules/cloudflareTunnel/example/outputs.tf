# ------------------------------------------------------------------
# Cloudflare Tunnel example: outputs
# ------------------------------------------------------------------

output "cloudflare_tunnel_instance_id" {
  description = "OCID of the Cloudflare Tunnel instance."
  value       = module.cloudflare_tunnel.instance_id
}

output "cloudflare_tunnel_private_ip" {
  description = "Private IP of the Cloudflare Tunnel instance."
  value       = module.cloudflare_tunnel.private_ip
}

output "cloudflared_ssh_command" {
  description = "SSH command for the cloudflared VM — reach the private IP with WARP up"
  value       = "ssh -i ~/.ssh/${module.cloudflare_tunnel.ssh_secret_name} opc@${module.cloudflare_tunnel.private_ip}"
}

output "cloudflared_ssh_secret_name" {
  description = "Vault secret holding the cloudflared VM SSH private key."
  value       = module.cloudflare_tunnel.ssh_secret_name
}
