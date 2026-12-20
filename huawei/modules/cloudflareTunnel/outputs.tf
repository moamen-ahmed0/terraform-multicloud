# ------------------------------------------------------------------
# Cloudflare Tunnel module: outputs
# ------------------------------------------------------------------
output "instance_id" {
  description = "ID of the Cloudflare Tunnel ECS connector."
  value       = huaweicloud_compute_instance.this.id
}

output "instance_name" {
  description = "Name of the Cloudflare Tunnel ECS connector."
  value       = huaweicloud_compute_instance.this.name
}

output "private_ip" {
  description = "Private IPv4 address assigned to the connector."
  value       = huaweicloud_compute_instance.this.network[0].fixed_ip_v4
}

output "security_group_id" {
  description = "ID of the connector security group."
  value       = huaweicloud_networking_secgroup.this.id
}

output "ssh_keypair_name" {
  description = "Huawei ECS key pair name."
  value       = huaweicloud_compute_keypair.this.name
}

output "ssh_private_key_secret_name" {
  description = "CSMS secret containing the generated SSH private key."
  value       = huaweicloud_csms_secret.ssh_private_key.name
}

output "cloudflare_tunnel_token_secret_name" {
  description = "CSMS secret containing the Cloudflare Tunnel token."
  value       = huaweicloud_csms_secret.cloudflare_tunnel_token.name
}

output "ecs_agency_name" {
  description = "IAM agency created for the ECS to read the Cloudflare CSMS secret."
  value       = huaweicloud_identity_agency.cloudflare_token_reader.name
}

output "kms_key_id" {
  description = "KMS key ID used by the system disk and CSMS secret."
  value       = huaweicloud_kms_key.this.key_id
}

output "selected_image" {
  description = "ECS image used by the connector."
  value = {
    id = var.image_id
  }
}
