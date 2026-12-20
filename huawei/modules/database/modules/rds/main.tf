# ------------------------------------------------------------------
# Database / RDS module: resources
# ------------------------------------------------------------------

# ==================================================================
# RDS Instance
# ==================================================================
resource "huaweicloud_rds_instance" "this" {
  name              = local.identifier
  flavor            = local.flavor
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_group_id = huaweicloud_networking_secgroup.rds.id

  availability_zone   = local.availability_zones
  time_zone           = var.db_instance.time_zone
  maintain_begin      = local.maintain_begin
  maintain_end        = local.maintain_end
  ha_replication_mode = local.ha_replication_mode

  # MySQL only - PostgreSQL rejects it and has SSL on already.
  ssl_enable = var.db_instance.engine == "mysql" ? true : null

  # PostgreSQL only - MySQL rejects it (DBS.280343).
  minor_version_auto_upgrade_enabled = var.db_instance.engine == "mysql" ? null : var.db_instance.auto_minor_version_upgrade

  # MySQL only, and only at creation - changing it replaces the instance.
  # Defaults to 0 like AWS RDS (Huawei's own default is 1), so replicas match.
  lower_case_table_names = var.db_instance.engine == "mysql" ? var.db_instance.lower_case_table_names : null

  # MySQL only. How long binlogs stay on the instance after backup (Huawei default 0).
  # A replication source or DR replica needs them, e.g. 168.
  binlog_retention_hours = var.db_instance.engine == "mysql" ? var.db_instance.binlog_retention_hours : null

  # Database Engine
  db {
    type     = local.db_type
    version  = var.db_instance.engine_version
    port     = local.db_port
    password = local.master_password
  }

  # Storage Configuration
  volume {
    type               = "CLOUDSSD"
    size               = var.db_instance.allocated_storage
    disk_encryption_id = huaweicloud_kms_key.rds_key.key_id
    limit_size         = local.autoscale_enabled ? var.db_instance.max_allocated_storage : null
    trigger_threshold  = local.autoscale_enabled ? 10 : null
  }

  # Backup Strategy
  backup_strategy {
    start_time = var.db_instance.backup_window
    keep_days  = var.db_instance.backup_retention_days
  }

  # Engine Parameters - Huawei's default template when none are set, otherwise
  # a custom template. Removed parameters go back to the engine default.
  param_group_id = local.param_group_id

  tags = local.common_tags

  lifecycle {
    # AZ list order from the data source can change - do not act on it.
    ignore_changes = [availability_zone]

    precondition {
      condition     = local.default_template_id != null
      error_message = "No default parameter template for ${local.db_type} ${var.db_instance.engine_version} - check db_engine_version."
    }
  }
}

# ==================================================================
# SQL Audit
# ==================================================================
# Settings live in local.sql_audit.
resource "huaweicloud_rds_sql_audit" "this" {
  instance_id       = huaweicloud_rds_instance.this.id
  keep_days         = local.sql_audit.keep_days
  audit_types       = local.sql_audit.audit_types
  reserve_auditlogs = local.sql_audit.reserve_auditlogs
}

# ==================================================================
# Parameter Template
# ==================================================================
# Huawei's built-in templates for this engine + version, e.g. Default-MySQL-8.4
data "huaweicloud_rds_parametergroups" "default" {
  datastore_name         = local.engine.template_type
  datastore_version_name = var.db_instance.engine_version
  user_defined           = false
}

resource "terraform_data" "parameters" {
  input = local.parameters
}

# Only when parameters are set - otherwise the instance uses the default template.
resource "huaweicloud_rds_parametergroup" "this" {
  count = length(local.parameters) > 0 ? 1 : 0

  # Unique per parameter set so the replacement can exist beside the old one.
  name        = "${local.identifier}-params-${substr(md5(jsonencode(local.parameters)), 0, 8)}"
  description = "Parameters for ${local.identifier}. Managed by Terraform - recreated on every change."
  values      = local.parameters

  datastore {
    type    = local.engine.template_type # lowercase - the API returns it that way and type is ForceNew
    version = var.db_instance.engine_version
  }

  lifecycle {
    create_before_destroy = true
    replace_triggered_by  = [terraform_data.parameters]
  }
}

# ==================================================================
# Security Group
# ==================================================================
resource "huaweicloud_networking_secgroup" "rds" {
  name                 = local.identifier
  description          = "${local.identifier} RDS security group"
  delete_default_rules = true

  lifecycle {
    create_before_destroy = true
  }
  tags = local.common_tags
}

resource "huaweicloud_networking_secgroup_rule" "rds_ingress" {
  for_each          = toset(var.allowed_cidr_blocks)
  security_group_id = huaweicloud_networking_secgroup.rds.id
  description       = "DB port from ${each.value}"
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  ports             = tostring(local.db_port)
  remote_ip_prefix  = each.value
}

# The default rules are deleted above, so the instance can't dial out at all.
# A replica that pulls from a source (cross-cloud replication) needs this.
resource "huaweicloud_networking_secgroup_rule" "rds_egress" {
  for_each          = toset(var.egress_cidr_blocks)
  security_group_id = huaweicloud_networking_secgroup.rds.id
  description       = "DB port to ${each.value}"
  direction         = "egress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  ports             = tostring(local.db_port)
  remote_ip_prefix  = each.value
}

# ==================================================================
# Storage Encryption (KMS)
# ==================================================================
resource "random_id" "rds_key_alias" {
  byte_length = 4
}

resource "huaweicloud_kms_key" "rds_key" {
  key_alias       = "${local.identifier}-rds-storage-key-${random_id.rds_key_alias.hex}"
  key_description = "Storage encryption for ${local.identifier}"
  key_usage       = "ENCRYPT_DECRYPT"
  pending_days    = "7"

  rotation_enabled = true

  tags = local.common_tags
}

# ==================================================================
# Credentials
# ==================================================================
resource "random_password" "master_password" {
  length           = 16
  override_special = "!@#%^*-_=+?"
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
}

# Was count-based when a custom password was allowed. Without this, the
# password is regenerated and root's password changes.
moved {
  from = random_password.master_password[0]
  to   = random_password.master_password
}

resource "huaweicloud_csms_secret" "rds_credentials" {
  name        = "${lower(local.base_name)}-rds-${var.name}"
  description = "Credentials for ${local.identifier}"

  secret_text = jsonencode({
    username = huaweicloud_rds_instance.this.db[0].user_name
    password = local.master_password
    engine   = var.db_instance.engine
    host     = huaweicloud_rds_instance.this.private_ips[0]
    port     = local.db_port
  })
  tags = local.common_tags
}
