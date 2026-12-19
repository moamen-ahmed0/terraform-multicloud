# ------------------------------------------------------------------
# Network / VPN module: outputs
# ------------------------------------------------------------------

output "drg_id" {
  description = "OCID of the DRG, or null when no connections are defined. Use as network_entity_id in route rules."
  value       = length(oci_core_drg.this) > 0 ? oci_core_drg.this[0].id : null
}

output "cpe_ids" {
  description = "Map of connection name to CPE OCID."
  value       = { for k, v in oci_core_cpe.this : k => v.id }
}

output "ipsec_ids" {
  description = "Map of connection name to IPSec connection OCID."
  value       = { for k, v in oci_core_ipsec.this : k => v.id }
}

output "tunnel_info" {
  description = <<-EOT
    Per-connection tunnel details to hand to the integration: OCI's public tunnel IPs
    and the CPE OCID used to download device config. Shared secrets are NOT here —
    fetch them with `oci network ip-sec-psk get` and send over a secure channel.
  EOT
  value = {
    for k, v in oci_core_ipsec.this : k => {
      ipsec_id          = v.id
      cpe_id            = oci_core_cpe.this[k].id
      cpe_ip            = oci_core_cpe.this[k].ip_address
      integration_cidrs = v.static_routes
    }
  }
}

output "tunnels" {
  description = <<-EOT
    Per-tunnel detail to hand to the integration: OCI's public endpoint IP for each
    of the two tunnels, plus the negotiated crypto and live status. Shared secrets
    are NOT here — read them with `oci network ip-sec-psk get` and send over a
    secure channel.
  EOT
  value = {
    for k, v in oci_core_ipsec_connection_tunnel_management.this : k => {
      tunnel_id    = v.tunnel_id
      display_name = v.display_name
      oracle_ip    = v.vpn_ip
      cpe_ip       = v.cpe_ip
      ike_version  = v.ike_version
      routing      = v.routing
      status       = v.status
    }
  }
}

output "route_table_ids" {
  description = "Map of VPN route table name to OCID."
  value       = { for k, v in oci_core_route_table.this : k => v.id }
}

output "subnet_ids" {
  description = "Map of VPN subnet name to OCID."
  value       = { for k, v in oci_core_subnet.this : k => v.id }
}

output "proxies" {
  description = "Per proxy: private IP, listen ports and the Vault secret holding its SSH private key."
  value = {
    for k, v in oci_core_instance.proxy : k => {
      private_ip      = v.private_ip
      ports           = [for f in var.proxies[k].forwards : f.listen]
      ssh_secret_name = oci_vault_secret.proxy_ssh[k].secret_name
    }
  }
}
