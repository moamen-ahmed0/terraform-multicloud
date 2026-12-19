# ------------------------------------------------------------------
# Database / PostgreSQL module: resources
# ------------------------------------------------------------------

# ==================================================================
# Locals
# ==================================================================

locals {
  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "database"
    Engine      = "postgresql"
  }

  # Governance tags applied as OCI defined tags under the governance tag namespace (var.tag_namespace) when
  # use_defined_tags is true; when false no governance tags are applied.
  defined_tags = var.use_defined_tags ? { for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v } : {}

  # OCI_OPTIMIZED_STORAGE bundles IOPS with storage size in fixed tiers.
  # The API takes iops, so we derive it from the requested storage size.
  # storage_gbs is validated against these keys in variables.tf.
  storage_iops_by_gbs = {
    200   = "75000"
    400   = "150000"
    800   = "300000"
    1600  = "600000"
    3200  = "900000"
    6400  = "1200000"
    12800 = "1500000"
    25600 = "3000000"
    51200 = "6000000"
  }
  db_iops = local.storage_iops_by_gbs[var.db_system.storage_gbs]
}

# ==================================================================
# PostgreSQL Connection Details
# ==================================================================
# Returns the database FQDN, since the DB system exposes only the private IP.

data "oci_psql_db_system_connection_detail" "this" {
  db_system_id = oci_psql_db_system.db.id
}

# ==================================================================
# KMS - PostgreSQL encryption key (used for vault secret)
# ==================================================================

resource "oci_kms_key" "postgresql" {
  compartment_id      = var.compartment_id
  display_name        = "${local.base_name}-${var.scope}-postgresql-key"
  management_endpoint = var.vault_management_endpoint
  protection_mode     = "HSM"

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# Random Suffix & Password
# ==================================================================

resource "random_id" "secret_suffix" {
  byte_length = 4
}

resource "random_password" "admin_password" {
  length           = 20
  special          = true
  override_special = "!-_."
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 1
}

# ==================================================================
# Vault Secret
# ==================================================================

resource "oci_vault_secret" "db_credentials" {
  compartment_id = var.compartment_id
  vault_id       = var.vault_id
  key_id         = oci_kms_key.postgresql.id
  secret_name    = lower(replace("${local.base_name}-${var.scope}-postgresql-credentials-${random_id.secret_suffix.hex}", "_", "-"))

  secret_content {
    content_type = "BASE64"
    content = base64encode(jsonencode({
      username = oci_psql_db_system.db.admin_username
      password = random_password.admin_password.result
      host     = data.oci_psql_db_system_connection_detail.this.primary_db_endpoint[0].fqdn
      ip       = oci_psql_db_system.db.network_details[0].primary_db_endpoint_private_ip
      port     = 5432
    }))
    stage = "CURRENT"
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# PostgreSQL NSG
# ==================================================================

resource "oci_core_network_security_group" "postgresql" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "${local.base_name}-${var.scope}-postgresql-nsg"

  defined_tags = local.defined_tags
}

resource "oci_core_network_security_group_security_rule" "postgresql_ingress_5432" {
  network_security_group_id = oci_core_network_security_group.postgresql.id
  direction                 = "INGRESS"
  protocol                  = "6"
  stateless                 = false
  source                    = var.vcn_cidr
  source_type               = "CIDR_BLOCK"

  tcp_options {
    destination_port_range {
      min = 5432
      max = 5432
    }
  }
}

resource "oci_core_network_security_group_security_rule" "postgresql_ingress_5432_extra" {
  for_each = toset(var.allowed_cidrs)

  network_security_group_id = oci_core_network_security_group.postgresql.id
  direction                 = "INGRESS"
  protocol                  = "6"
  stateless                 = false
  source                    = each.value
  source_type               = "CIDR_BLOCK"

  tcp_options {
    destination_port_range {
      min = 5432
      max = 5432
    }
  }
}

resource "oci_core_network_security_group_security_rule" "postgresql_egress_all" {
  network_security_group_id = oci_core_network_security_group.postgresql.id
  direction                 = "EGRESS"
  protocol                  = "all"
  stateless                 = false
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
}

# ==================================================================
# PostgreSQL Configuration
# ==================================================================

data "oci_psql_default_configurations" "default" {
  db_version                  = var.db_system.db_version
  shape                       = "PostgreSQL.${var.db_system.shape}"
  instance_ocpu_count         = var.db_system.instance_ocpu_count
  instance_memory_size_in_gbs = var.db_system.instance_memory_size_in_gbs
}

resource "oci_psql_configuration" "custom" {
  count = length(var.configurations) > 0 ? 1 : 0

  compartment_id              = var.compartment_id
  db_version                  = var.db_system.db_version
  display_name                = lower(replace("${local.base_name}-${var.scope}-postgresql-config", "_", "-"))
  description                 = "Custom PostgreSQL configuration for ${var.environment} ${var.scope}"
  shape                       = var.db_system.shape
  is_flexible                 = true
  instance_ocpu_count         = null
  instance_memory_size_in_gbs = null

  db_configuration_overrides {
    dynamic "items" {
      for_each = var.configurations
      content {
        config_key             = items.value.name
        overriden_config_value = items.value.value
      }
    }
  }

  defined_tags = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# PostgreSQL DB System
# ==================================================================

resource "oci_psql_db_system" "db" {
  # Identity
  compartment_id = var.compartment_id
  display_name   = lower(replace("${local.base_name}-${var.scope}-postgresql", "_", "-"))
  description    = "${var.environment} ${var.scope} PostgreSQL DB System"

  # Instance
  db_version                  = var.db_system.db_version
  shape                       = "PostgreSQL.${var.db_system.shape}"
  instance_count              = var.db_system.instance_count
  instance_ocpu_count         = var.db_system.instance_ocpu_count
  instance_memory_size_in_gbs = var.db_system.instance_memory_size_in_gbs

  # Configuration
  config_id    = length(var.configurations) > 0 ? oci_psql_configuration.custom[0].id : data.oci_psql_default_configurations.default.default_configuration_collection[0].items[0].id
  apply_config = "RESTART" # Restart on config changes so static parameters (e.g. max_connections) apply.

  # Storage
  storage_details {
    system_type           = "OCI_OPTIMIZED_STORAGE"
    is_regionally_durable = false
    availability_domain   = var.availability_domain
    iops                  = local.db_iops
  }

  # Network
  network_details {
    subnet_id = var.db_system.subnet_id
    nsg_ids   = [oci_core_network_security_group.postgresql.id]
  }

  # Credentials
  credentials {
    username = "${var.environment}_admin"
    password_details {
      password_type = "PLAIN_TEXT"
      password      = random_password.admin_password.result
    }
  }

  # Restore from a backup ("BACKUP") or clone a DB system at a point in time ("PITR"); omit for a fresh DB.
  dynamic "source" {
    for_each = var.db_system.restore != null ? [var.db_system.restore] : []
    content {
      source_type     = source.value.source_type
      backup_id       = source.value.source_type == "BACKUP" ? source.value.backup_id : null
      db_system_id    = source.value.source_type == "PITR" ? source.value.db_system_id : null
      time_to_restore = source.value.source_type == "PITR" ? source.value.time_to_restore : null
    }
  }

  # Backup policy enables scheduled backups.
  management_policy {
    dynamic "backup_policy" {
      for_each = var.db_system.backup_enabled ? [1] : []
      content {
        kind           = "DAILY"
        backup_start   = var.db_system.backup_window
        retention_days = var.db_system.backup_retention_days
      }
    }

    # Point-in-time recovery. STANDARD requires restore_days, so it tracks backup_retention_days.
    dynamic "pitr_policy" {
      for_each = var.db_system.pitr_enabled ? [1] : []
      content {
        kind         = "STANDARD"
        restore_days = var.db_system.backup_retention_days
      }
    }

    maintenance_window_start = var.db_system.maintenance_window
  }

  # Tags — core database resource additionally carries ResourceType=database.
  defined_tags = merge(local.defined_tags, var.use_defined_tags ? { "${var.tag_namespace}.ResourceType" = "database" } : {})
}
