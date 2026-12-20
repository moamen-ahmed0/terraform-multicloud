# ------------------------------------------------------------------
# Cloudflare Tunnel module: resources
# ------------------------------------------------------------------

# ==================================================================
# Data Sources
# ==================================================================
data "huaweicloud_vpc_subnet" "selected" {
  id = var.subnet_id
}

# ==================================================================
# SSH Keypair
# ==================================================================
resource "tls_private_key" "ssh" {
  algorithm = "ED25519"
}

resource "huaweicloud_compute_keypair" "this" {
  name       = "${local.name}-key"
  public_key = tls_private_key.ssh.public_key_openssh
}

# ==================================================================
# Secret Encryption (KMS)
# ==================================================================
resource "huaweicloud_kms_key" "this" {
  key_alias        = "${local.name}-key"
  key_description  = "Encrypts the Cloudflare connector system disk and SSH secret"
  key_usage        = "ENCRYPT_DECRYPT"
  pending_days     = "7"
  rotation_enabled = true
  tags             = local.common_tags
}

# CSMS requires an initial non-empty value. Replace this placeholder in CSMS
# with the Cloudflare token; the lifecycle rule prevents Terraform from
# overwriting that externally managed value on future applies.
resource "huaweicloud_csms_secret" "cloudflare_tunnel_token" {
  name        = "${local.name}-token"
  description = "Cloudflare Tunnel token for ${local.name}"
  kms_key_id  = huaweicloud_kms_key.this.key_id
  secret_text = local.cloudflare_tunnel_token_placeholder
  tags        = local.common_tags

  lifecycle {
    ignore_changes = [secret_text]
  }
}

resource "huaweicloud_csms_secret" "ssh_private_key" {
  name        = "${local.name}-ssh-private-key"
  description = "SSH private key for ${local.name}"
  kms_key_id  = huaweicloud_kms_key.this.key_id

  secret_text = jsonencode({
    keypair_name = huaweicloud_compute_keypair.this.name
    private_key  = tls_private_key.ssh.private_key_openssh
  })

  tags = local.common_tags
}

# ==================================================================
# ECS CSMS Reader Agency
# ==================================================================
# ECS obtains short-lived credentials for this agency through its metadata
# service. KMS CMKFullAccess is required by CSMS to decrypt the secret value.
resource "huaweicloud_identity_agency" "cloudflare_token_reader" {
  name                   = "${local.name}-csms-reader"
  description            = "Allows the Cloudflare Tunnel ECS to read its CSMS token."
  delegated_service_name = "op_svc_ecs"
  duration               = "FOREVER"

  project_role {
    project = var.region
    roles = [
      "CSMS ReadOnlyAccess",
      "KMS CMKFullAccess",
    ]
  }
}

# ==================================================================
# Security Group
# ==================================================================
resource "huaweicloud_networking_secgroup" "this" {
  name                 = "${local.name}-sg"
  description          = "Security group for the Cloudflare Tunnel connector"
  delete_default_rules = true
  tags                 = local.common_tags
}

resource "huaweicloud_networking_secgroup_rule" "ssh" {
  for_each = toset(var.ssh_cidrs)

  security_group_id = huaweicloud_networking_secgroup.this.id
  description       = "SSH from ${each.value}"
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  ports             = "22"
  remote_ip_prefix  = each.value
}

resource "huaweicloud_networking_secgroup_rule" "egress" {
  security_group_id = huaweicloud_networking_secgroup.this.id
  description       = "Outbound package installation and Cloudflare Tunnel traffic"
  direction         = "egress"
  ethertype         = "IPv4"
  remote_ip_prefix  = "0.0.0.0/0"
}

# ==================================================================
# Connector Instance
# ==================================================================
# Huawei does not reliably apply changed user data to an existing ECS. Replace
# the connector only when its bootstrap configuration changes.
resource "terraform_data" "cloud_init" {
  triggers_replace = sha256(local.cloud_init)
}

resource "huaweicloud_compute_instance" "this" {
  name               = local.name
  description        = "Cloudflare Tunnel connector for ${var.environment}"
  availability_zone  = local.availability_zone
  flavor_id          = "x1.2u.4g"
  image_id           = var.image_id
  key_pair           = huaweicloud_compute_keypair.this.name
  agency_name        = huaweicloud_identity_agency.cloudflare_token_reader.name
  security_group_ids = [huaweicloud_networking_secgroup.this.id]

  system_disk_type       = "GPSSD"
  system_disk_size       = 20
  system_disk_kms_key_id = huaweicloud_kms_key.this.key_id

  user_data = local.cloud_init

  network {
    uuid        = var.subnet_id
    fixed_ip_v4 = null
  }

  tags = local.common_tags

  lifecycle {
    replace_triggered_by = [terraform_data.cloud_init]

    precondition {
      condition     = data.huaweicloud_vpc_subnet.selected.vpc_id == var.vpc_id
      error_message = "The selected Cloudflare subnet does not belong to the supplied VPC."
    }

    precondition {
      condition     = length(trimspace(var.evs_kms_agency_id)) > 0
      error_message = "evs_kms_agency_id must be the ID of the IAM-managed EVSAccessKMS agency."
    }
  }

}
