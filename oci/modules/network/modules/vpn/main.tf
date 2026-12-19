# ------------------------------------------------------------------
# Network / VPN module: resources
# ------------------------------------------------------------------

# ==================================================================
# VPN — site-to-site IPSec
# ==================================================================

# ==================================================================
# Locals
# ==================================================================
locals {
  defined_tags = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}

  # Only create the DRG when there is at least one connection to attach.
  enabled = length(var.connections) > 0 ? 1 : 0

  # Creates one fixed entry per OCI tunnel, keeping for_each plan-safe while tunnel IDs remain unknown until the connection exists.
  tunnels = merge([
    for conn_key, conn in var.connections : {
      for idx in [0, 1] : "${conn_key}-${idx + 1}" => {
        conn_key     = conn_key
        index        = idx
        conn         = conn
        display_name = try(conn.tunnel_names[idx], "tunnel-${idx + 1}")
      }
    }
  ]...)
}

# ==================================================================
# DRG - Dynamic Routing Gateway
# ==================================================================
resource "oci_core_drg" "this" {
  count = local.enabled # one DRG for all peers; none when there are no connections

  compartment_id = var.compartment_id
  display_name   = "${local.base_name}-drg"

  defined_tags = local.defined_tags
}

resource "oci_core_drg_attachment" "vcn" {
  count = local.enabled

  drg_id       = oci_core_drg.this[0].id
  display_name = "${local.base_name}-drg-attachment"

  # A DRG does not belong to a VCN — this is what binds the two.
  network_details {
    id   = var.vcn_id
    type = "VCN"
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# CPE - Customer Premises Equipment
# ==================================================================
resource "oci_core_cpe" "this" {
  for_each = var.connections # one per peer

  compartment_id = var.compartment_id
  display_name   = "${local.base_name}-${each.key}-cpe"
  is_private     = false                     # their endpoint is a public internet IP
  ip_address     = each.value.cpe_ip_address # their VPN endpoint; changing it replaces the tunnel

  defined_tags = local.defined_tags
}

# ==================================================================
# IPSec Connection
# ==================================================================
resource "oci_core_ipsec" "this" {
  for_each = var.connections # one per peer; each creates two tunnels

  compartment_id = var.compartment_id
  display_name   = "${local.base_name}-${each.key}-ipsec"
  drg_id         = oci_core_drg.this[0].id        # our side
  cpe_id         = oci_core_cpe.this[each.key].id # their side

  static_routes = each.value.static_routes # Integration-side CIDRs reachable over the tunnel.

  # Their IKE identifier. Only set when their device is behind NAT and identifies
  # itself as something other than its public IP; OCI defaults it to the CPE IP.
  cpe_local_identifier      = each.value.cpe_local_identifier
  cpe_local_identifier_type = each.value.cpe_local_identifier != null ? "IP_ADDRESS" : null

  defined_tags = local.defined_tags
}

# ==================================================================
# IPSec Logs - IKE / IPSec negotiation
# ==================================================================
resource "oci_logging_log_group" "vpn" {
  count = local.enabled

  compartment_id = var.compartment_id
  display_name   = "${local.base_name}-vpn-logs"
  description    = "Log group for Site-to-Site VPN logs"

  defined_tags = local.defined_tags
}

resource "oci_logging_log" "ipsec" {
  for_each = var.connections

  display_name       = "${local.base_name}-${each.key}-ipsec-log"
  log_group_id       = oci_logging_log_group.vpn[0].id
  log_type           = "SERVICE"
  is_enabled         = true
  retention_duration = 180

  configuration {
    source {
      category    = "read"
      resource    = oci_core_ipsec.this[each.key].id
      service     = "oci_c3_vpn"
      source_type = "OCISERVICE"
    }
    compartment_id = var.compartment_id
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# Tunnel Configuration
# ==================================================================
data "oci_core_ipsec_connection_tunnels" "this" {
  for_each = var.connections

  ipsec_id = oci_core_ipsec.this[each.key].id # tunnel OCIDs exist only after the connection, so list them
}

resource "oci_core_ipsec_connection_tunnel_management" "this" {
  for_each = local.tunnels # two entries per connection

  ipsec_id  = oci_core_ipsec.this[each.value.conn_key].id
  tunnel_id = data.oci_core_ipsec_connection_tunnels.this[each.value.conn_key].ip_sec_connection_tunnels[each.value.index].id # adopts a tunnel OCI already made

  display_name = each.value.display_name
  ike_version  = each.value.conn.ike_version # V1 | V2
  routing      = each.value.conn.routing     # STATIC | POLICY


  # Omit the block to keep OCI's default proposal.
  dynamic "phase_one_details" {
    for_each = each.value.conn.phase_one != null ? [each.value.conn.phase_one] : []

    content {
      is_custom_phase_one_config      = true # required before the values below take effect
      custom_encryption_algorithm     = phase_one_details.value.encryption_algorithm
      custom_authentication_algorithm = phase_one_details.value.authentication_algorithm
      custom_dh_group                 = phase_one_details.value.dh_group
      lifetime                        = phase_one_details.value.lifetime # seconds, max 36000
    }
  }

  dynamic "phase_two_details" {
    for_each = each.value.conn.phase_two != null ? [each.value.conn.phase_two] : []

    content {
      is_custom_phase_two_config      = true
      custom_encryption_algorithm     = phase_two_details.value.encryption_algorithm
      custom_authentication_algorithm = phase_two_details.value.authentication_algorithm # null with a GCM cipher
      is_pfs_enabled                  = phase_two_details.value.pfs_enabled
      dh_group                        = phase_two_details.value.dh_group
      lifetime                        = phase_two_details.value.lifetime # seconds, max 14400
    }
  }

  # One SA per selector pair. Only read when routing = "POLICY".
  dynamic "encryption_domain_config" {
    for_each = each.value.conn.encryption_domain != null ? [each.value.conn.encryption_domain] : []

    content {
      oracle_traffic_selector = encryption_domain_config.value.oracle_traffic_selector
      cpe_traffic_selector    = encryption_domain_config.value.cpe_traffic_selector
    }
  }
}

# ==================================================================
# Route Tables
# ==================================================================
resource "oci_core_route_table" "this" {
  for_each = var.route_tables

  display_name   = "${each.key}-routeTable"
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id

  dynamic "route_rules" {
    for_each = concat(
      each.value.gateway_rules,
      flatten([
        for conn in each.value.connections : [
          # The peer's networks: its selectors under POLICY, else its static routes
          for cidr in(var.connections[conn].encryption_domain != null ? var.connections[conn].encryption_domain.cpe_traffic_selector : var.connections[conn].static_routes) : {
            description       = "${upper(conn)} integration network via DRG"
            destination       = cidr
            destination_type  = "CIDR_BLOCK"
            network_entity_id = oci_core_drg.this[0].id
          }
        ]
      ]),
      each.value.peering_rules
    )

    content {
      description       = route_rules.value.description
      destination       = route_rules.value.destination
      destination_type  = route_rules.value.destination_type
      network_entity_id = route_rules.value.network_entity_id
    }
  }

  defined_tags = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# Subnets
# ==================================================================
resource "oci_core_subnet" "this" {
  for_each = var.subnets

  display_name               = each.key
  compartment_id             = var.compartment_id
  vcn_id                     = var.vcn_id
  cidr_block                 = each.value.cidr_block
  dns_label                  = each.value.dns_label
  prohibit_public_ip_on_vnic = true

  route_table_id    = oci_core_route_table.this[each.value.route_table].id
  dhcp_options_id   = var.dhcp_options_id
  security_list_ids = [var.security_list_id]

  defined_tags = local.defined_tags
}

# ==================================================================
# Proxies - nginx TCP forwarders in the VPN subnets
# ==================================================================
data "oci_identity_availability_domain" "ad" {
  count = length(var.proxies) > 0 ? 1 : 0

  compartment_id = var.compartment_id
  ad_number      = 1
}

data "oci_core_images" "os" {
  count = length(var.proxies) > 0 ? 1 : 0

  compartment_id           = var.compartment_id
  operating_system         = "Oracle Linux"
  operating_system_version = "9"
  shape                    = "VM.Standard.E6.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# cloud-init: nginx TCP forwards, SSH hardening, security updates
locals {
  proxy_cloud_init = {
    for name, p in var.proxies : name => "#cloud-config\n${yamlencode({
      # nginx.org stable repo: OL9 AppStream ships older backported builds (1.20-1.26)
      yum_repos = {
        nginx-stable = {
          name            = "nginx stable repo"
          baseurl         = "https://nginx.org/packages/rhel/9/$basearch/"
          enabled         = true
          gpgcheck        = true
          gpgkey          = "https://nginx.org/keys/nginx_signing.key"
          module_hotfixes = true # keep AppStream's nginx module streams from hiding these packages
        }
      }
      # nginx.org builds include the stream module, so no nginx-mod-stream
      packages = [["nginx", var.proxy_nginx_version], "policycoreutils-python-utils", "dnf-automatic", "python3-dnf-plugin-versionlock"]
      write_files = [
        {
          path    = "/etc/nginx/nginx.conf"
          content = templatefile("${path.module}/templates/nginx.conf.tftpl", { forwards = p.forwards, allowed_cidrs = var.proxy_allowed_cidrs })
        },
        {
          path    = "/etc/ssh/sshd_config.d/10-hardening.conf"
          content = "PermitRootLogin no\nPasswordAuthentication no\nKbdInteractiveAuthentication no\nX11Forwarding no\n"
        },
        {
          path    = "/etc/dnf/automatic.conf"
          content = "[commands]\nupgrade_type = security\napply_updates = yes\n"
        },
      ]
      runcmd = concat(
        [
          # AppStream's nginx has a higher epoch (2:1.20) than nginx.org's (1:1.30), so dnf-automatic would otherwise "upgrade" back to it
          "dnf versionlock add nginx",
          "setsebool -P httpd_can_network_connect 1",
        ],
        flatten([for f in p.forwards : [
          "semanage port -a -t http_port_t -p tcp ${f.listen} || semanage port -m -t http_port_t -p tcp ${f.listen}",
          "firewall-cmd --permanent --add-port=${f.listen}/tcp",
        ]]),
        [
          "firewall-cmd --permanent --remove-service=cockpit --remove-service=dhcpv6-client || true",
          "firewall-cmd --reload",
          "systemctl restart sshd",
          "systemctl enable --now nginx dnf-automatic.timer",
        ]
      )
    })}"
  }
}

# Encrypts the proxies' SSH key secrets.
resource "oci_kms_key" "this" {
  count = length(var.proxies) > 0 ? 1 : 0

  compartment_id      = var.compartment_id
  display_name        = "${local.base_name}-vpn-proxy-key"
  management_endpoint = var.vault_management_endpoint
  protection_mode     = "HSM"

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  defined_tags = local.defined_tags
}

resource "tls_private_key" "proxy" {
  for_each = var.proxies

  algorithm = "ED25519"
}

resource "oci_vault_secret" "proxy_ssh" {
  for_each = var.proxies

  compartment_id = var.compartment_id
  vault_id       = var.vault_id
  key_id         = oci_kms_key.this[0].id
  secret_name    = "${local.base_name}-vpn-${each.key}-ssh-key"
  description    = "SSH private key for the ${var.environment} ${each.key} proxy"

  secret_content {
    content_type = "BASE64"
    content      = base64encode(tls_private_key.proxy[each.key].private_key_openssh)
    stage        = "CURRENT"
  }

  defined_tags = local.defined_tags
}

resource "oci_core_instance" "proxy" {
  for_each = var.proxies

  compartment_id      = var.compartment_id
  availability_domain = data.oci_identity_availability_domain.ad[0].name
  display_name        = "${local.base_name}-${each.key}"
  shape               = "VM.Standard.E6.Flex"

  shape_config {
    ocpus         = 1
    memory_in_gbs = 4
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.os[0].images[0].id
    boot_volume_size_in_gbs = 50
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.this[each.value.subnet].id
    private_ip       = each.value.private_ip
    assign_public_ip = false
  }

  # IMDSv2 only; encrypt boot volume traffic
  is_pv_encryption_in_transit_enabled = true

  instance_options {
    are_legacy_imds_endpoints_disabled = true
  }

  metadata = {
    user_data           = base64encode(local.proxy_cloud_init[each.key])
    ssh_authorized_keys = tls_private_key.proxy[each.key].public_key_openssh
  }

  defined_tags = local.defined_tags

  # Newer images must not replace a running proxy
  lifecycle {
    ignore_changes = [source_details[0].source_id]
  }
}
