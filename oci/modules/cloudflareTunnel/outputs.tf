# ------------------------------------------------------------------
# Cloudflare Tunnel module: outputs
# ------------------------------------------------------------------

output "instance_id" {
  description = "OCID of the Cloudflare Tunnel instance."
  value       = oci_core_instance.this.id
}

output "private_ip" {
  description = "Private IP of the Cloudflare Tunnel instance VNIC."
  value       = oci_core_instance.this.private_ip
}

output "nsg_id" {
  description = "OCID of the NSG attached to the Cloudflare Tunnel VNIC."
  value       = oci_core_network_security_group.this.id
}

output "ssh_secret_name" {
  description = "Name of the Vault secret holding the instance SSH private key. Fetch with: oci vault secret-bundle get-secret-bundle-by-name."
  value       = oci_vault_secret.ssh.secret_name
}

output "tunnel_token_version" {
  description = "Current version of the tunnel token secret; changes when the token is updated in the Vault."
  value       = oci_vault_secret.tunnel_token.current_version_number
}
