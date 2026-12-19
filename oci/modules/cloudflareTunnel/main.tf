# ------------------------------------------------------------------
# Cloudflare Tunnel module: resources
# ------------------------------------------------------------------

# ==================================================================
# Locals
# ==================================================================

locals {
  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "cloudflareTunnel"
  }

  # Governance tags applied as OCI defined tags under the governance tag namespace (var.tag_namespace) when
  # use_defined_tags is true; when false no governance tags are applied.
  defined_tags = var.use_defined_tags ? { for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v } : {}
}

# ==================================================================
# Data Sources
# ==================================================================

data "oci_identity_availability_domain" "ad" {
  compartment_id = var.compartment_id
  ad_number      = 1
}

data "oci_core_images" "os" {
  compartment_id           = var.compartment_id
  operating_system         = "Oracle Linux"
  operating_system_version = "9"
  shape                    = "VM.Standard.E6.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# ==================================================================
# KMS — encrypts this module's secrets (SSH key + tunnel token)
# ==================================================================

resource "oci_kms_key" "this" {
  compartment_id      = var.compartment_id
  display_name        = "${local.base_name}-cloudflare-tunnel-key"
  management_endpoint = var.vault_management_endpoint
  protection_mode     = "HSM"

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# SSH Key
# ==================================================================

resource "tls_private_key" "ssh" {
  algorithm = "ED25519"
}

resource "oci_vault_secret" "ssh" {
  compartment_id = var.compartment_id
  vault_id       = var.vault_id
  key_id         = oci_kms_key.this.id
  secret_name    = "${local.base_name}-tunnel-ssh-key"
  description    = "SSH private key for the ${var.environment} Cloudflare Tunnel instance"

  secret_content {
    content_type = "BASE64"
    content      = base64encode(tls_private_key.ssh.private_key_openssh)
    stage        = "CURRENT"
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# Tunnel Token
# ==================================================================
resource "oci_vault_secret" "tunnel_token" {
  compartment_id = var.compartment_id
  vault_id       = var.vault_id
  key_id         = oci_kms_key.this.id
  secret_name    = "${local.base_name}-tunnel-token"
  description    = "Cloudflare Tunnel token for the ${var.environment} cloudflared instance"

  secret_content {
    content_type = "BASE64"
    content      = base64encode("SET_TOKEN_IN_VAULT_CONSOLE")
    stage        = "CURRENT"
  }

  # Content is set by hand in the Vault console.
  lifecycle {
    ignore_changes = [secret_content]
  }

  defined_tags = local.defined_tags
}

# Tracks the token version (not the value); a new version in the Vault replaces the instance.
resource "terraform_data" "tunnel_token" {
  input = oci_vault_secret.tunnel_token.current_version_number
}

# Lets only this instance read only this secret (instance principal).
resource "oci_identity_policy" "tunnel_token" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-cloudflare-tunnel-policy"
  description    = "Cloudflare Tunnel instance reads its token from the Vault"

  statements = [
    "Allow any-user to read secret-bundles in compartment id ${var.compartment_id} where all {request.principal.type = 'instance', request.principal.id = '${oci_core_instance.this.id}', target.secret.id = '${oci_vault_secret.tunnel_token.id}'}",
  ]

  defined_tags = local.defined_tags
}

# ==================================================================
# Network Security Group
# ==================================================================

resource "oci_core_network_security_group" "this" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "${local.base_name}-cloudflare-tunnel-nsg"

  defined_tags = local.defined_tags
}

# SSH ingress
resource "oci_core_network_security_group_security_rule" "ssh_ingress" {
  for_each = toset(var.ssh_cidrs)

  network_security_group_id = oci_core_network_security_group.this.id
  direction                 = "INGRESS"
  protocol                  = "6" # TCP
  source                    = each.value
  source_type               = "CIDR_BLOCK"
  description               = "SSH from ${each.value}"

  tcp_options {
    destination_port_range {
      min = 22
      max = 22
    }
  }
}

# Egress — required for the tunnel (TCP/UDP 7844 to Cloudflare edge) and package installs.
resource "oci_core_network_security_group_security_rule" "egress_all" {
  network_security_group_id = oci_core_network_security_group.this.id
  direction                 = "EGRESS"
  protocol                  = "all"
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
  description               = "Allow all outbound (cloudflare tunnel + package updates)"
}

# ==================================================================
# Cloudflare Tunnel Instance
# ==================================================================

resource "oci_core_instance" "this" {
  compartment_id      = var.compartment_id
  availability_domain = data.oci_identity_availability_domain.ad.name
  display_name        = "${local.base_name}-cloudflare-tunnel"
  shape               = "VM.Standard.E6.Flex"

  shape_config {
    ocpus         = 2
    memory_in_gbs = 4
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.os.images[0].id
    boot_volume_size_in_gbs = 50
  }

  lifecycle {
    ignore_changes       = [source_details[0].source_id]
    replace_triggered_by = [terraform_data.tunnel_token]
  }

  create_vnic_details {
    subnet_id        = var.subnet_id
    assign_public_ip = false
    nsg_ids          = [oci_core_network_security_group.this.id]
  }

  metadata = {
    user_data = base64encode(templatefile("${path.module}/scripts/install-cloudflare-tunnel.sh.tpl", {
      token_secret_id = oci_vault_secret.tunnel_token.id
    }))
    ssh_authorized_keys = tls_private_key.ssh.public_key_openssh
  }

  # Core compute resource additionally carries ResourceType=compute.
  defined_tags = merge(local.defined_tags, var.use_defined_tags ? { "${var.tag_namespace}.ResourceType" = "compute" } : {})
}
