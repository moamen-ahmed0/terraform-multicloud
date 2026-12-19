# ------------------------------------------------------------------
# Database / MySQL module: resources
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
    Engine      = "mysql"
  }

  # Governance tags applied as OCI defined tags under the governance tag namespace (var.tag_namespace) when
  # use_defined_tags is true; when false no governance tags are applied.
  defined_tags = var.use_defined_tags ? { for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v } : {}
}

# ==================================================================
# KMS - MySQL encryption key
# ==================================================================

resource "oci_kms_key" "mysql" {
  compartment_id      = var.compartment_id
  display_name        = "${local.base_name}-${var.scope}-mysql-key"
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
  key_id         = oci_kms_key.mysql.id
  secret_name    = lower(replace("${local.base_name}-${var.scope}-mysql-credentials-${random_id.secret_suffix.hex}", "_", "-"))

  secret_content {
    content_type = "BASE64"
    content = base64encode(jsonencode({
      username = oci_mysql_mysql_db_system.db.admin_username
      password = random_password.admin_password.result
      host     = oci_mysql_mysql_db_system.db.endpoints[0].hostname
      ip       = oci_mysql_mysql_db_system.db.ip_address
      port     = oci_mysql_mysql_db_system.db.port
    }))
    stage = "CURRENT"
  }

  defined_tags = local.defined_tags
}


# ==================================================================
# IAM - Policies
# ==================================================================

resource "oci_identity_policy" "mysql" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-${var.scope}-mysql-policies"
  description    = "IAM policies for ${var.scope} MySQL in ${var.environment}"

  statements = [
    # BYOK: let mysqldbsystem service principal delegate to the customer-managed key
    "Allow any-user to use key-delegate in compartment id ${var.compartment_id} where all {request.principal.type='mysqldbsystem', request.resource.compartment.id='${var.compartment_id}'}",

    # Block volumes (DB storage) + Object Storage (backups) need to use the key
    "Allow service blockstorage, objectstorage-${var.region} to use keys in compartment id ${var.compartment_id} where target.key.id = '${oci_kms_key.mysql.id}'",

    # Tenancy-level endorsements for volume + backup + bucket operations performed by the DB system
    "Endorse any-user to {VOLUME_UPDATE, VOLUME_INSPECT, VOLUME_CREATE, VOLUME_BACKUP_READ, VOLUME_BACKUP_UPDATE, BUCKET_UPDATE, VOLUME_GROUP_BACKUP_CREATE, VOLUME_BACKUP_COPY, VOLUME_BACKUP_CREATE, TAG_NAMESPACE_INSPECT, TAG_NAMESPACE_USE} in any-tenancy where request.principal.type = 'mysqldbsystem'",
    "Endorse any-user to associate keys in tenancy with volumes in any-tenancy where request.principal.type = 'mysqldbsystem'",
    "Endorse any-user to associate keys in tenancy with volume-backups in any-tenancy where request.principal.type = 'mysqldbsystem'",
    "Endorse any-user to associate keys in tenancy with buckets in any-tenancy where request.principal.type = 'mysqldbsystem'",

    # NSG + VNIC management performed by the DB system in the customer's subnet
    "Allow any-user to {NETWORK_SECURITY_GROUP_UPDATE_MEMBERS} in compartment id ${var.compartment_id} where all {request.principal.type='mysqldbsystem', request.resource.compartment.id='${var.compartment_id}'}",
    "Allow any-user to {VNIC_CREATE, VNIC_UPDATE, VNIC_ASSOCIATE_NETWORK_SECURITY_GROUP, VNIC_DISASSOCIATE_NETWORK_SECURITY_GROUP} in compartment id ${var.compartment_id} where all {request.principal.type='mysqldbsystem', request.resource.compartment.id='${var.compartment_id}'}",
  ]

  defined_tags = local.defined_tags
}


# ==================================================================
# MySQL NSG
# ==================================================================

resource "oci_core_network_security_group" "mysql" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "${local.base_name}-${var.scope}-mysql-nsg"

  defined_tags = local.defined_tags
}

resource "oci_core_network_security_group_security_rule" "mysql_ingress_3306" {
  network_security_group_id = oci_core_network_security_group.mysql.id
  direction                 = "INGRESS"
  protocol                  = "6"
  stateless                 = false

  source      = var.vcn_cidr
  source_type = "CIDR_BLOCK"

  tcp_options {
    destination_port_range {
      min = 3306
      max = 3306
    }
  }
}

resource "oci_core_network_security_group_security_rule" "mysql_ingress_3306_extra" {
  for_each = toset(var.allowed_cidrs)

  network_security_group_id = oci_core_network_security_group.mysql.id
  direction                 = "INGRESS"
  protocol                  = "6"
  stateless                 = false

  source      = each.value
  source_type = "CIDR_BLOCK"

  tcp_options {
    destination_port_range {
      min = 3306
      max = 3306
    }
  }
}

resource "oci_core_network_security_group_security_rule" "mysql_ingress_33060" {
  network_security_group_id = oci_core_network_security_group.mysql.id
  direction                 = "INGRESS"
  protocol                  = "6"
  stateless                 = false

  source      = var.vcn_cidr
  source_type = "CIDR_BLOCK"

  tcp_options {
    destination_port_range {
      min = 33060
      max = 33060
    }
  }
}

resource "oci_core_network_security_group_security_rule" "mysql_egress_all" {
  network_security_group_id = oci_core_network_security_group.mysql.id
  direction                 = "EGRESS"
  protocol                  = "all"
  stateless                 = false

  destination      = "0.0.0.0/0"
  destination_type = "CIDR_BLOCK"
}



# ==================================================================
# IAM propagation delay
# ==================================================================

resource "time_sleep" "iam_propagation" {
  create_duration = "60s"
  depends_on      = [oci_identity_policy.mysql]
}


# ==================================================================
# MySQL Configuration
# ==================================================================
# Ref: https://docs.oracle.com/en-us/iaas/api/#/en/mysql/20190415/datatypes/ConfigurationVariables

data "oci_mysql_mysql_configurations" "default" {
  compartment_id = var.compartment_id
  shape_name     = var.db_system.shape_name
  type           = ["DEFAULT"]
  state          = "ACTIVE"
  display_name   = "${var.db_system.shape_name}.${var.db_system.is_highly_available ? "HA" : "Standalone"}"
}

resource "oci_mysql_mysql_configuration" "custom" {
  count = length(var.configurations) > 0 ? 1 : 0

  compartment_id = var.compartment_id
  shape_name     = var.db_system.shape_name
  display_name   = lower(replace("${local.base_name}-${var.scope}-mysql-config-${random_id.secret_suffix.hex}", "_", "-"))
  description    = "Custom MySQL configuration for ${var.environment} ${var.scope}"

  dynamic "options" {
    for_each = var.configurations
    content {
      name  = options.value.name
      value = options.value.value
    }
  }

  defined_tags = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# MySQL DB System
# ==================================================================

resource "oci_mysql_mysql_db_system" "db" {
  # Identity & placement
  compartment_id      = var.compartment_id
  availability_domain = var.availability_domain
  subnet_id           = var.db_system.subnet_id

  # Instance
  display_name            = lower(replace("${local.base_name}-${var.scope}-mysql", "_", "-"))
  description             = "${var.environment} ${var.scope} MySQL DB System"
  shape_name              = var.db_system.shape_name
  mysql_version           = var.db_system.mysql_version
  is_highly_available     = var.db_system.is_highly_available
  data_storage_size_in_gb = var.db_system.data_storage_size_in_gb

  # Configuration
  configuration_id = length(var.configurations) > 0 ? oci_mysql_mysql_configuration.custom[0].id : data.oci_mysql_mysql_configurations.default.configurations[0].id

  # Credentials
  admin_username = "${local.base_name}-admin"
  admin_password = random_password.admin_password.result

  # Network
  nsg_ids        = [oci_core_network_security_group.mysql.id]
  hostname_label = "${local.base_name}-${var.scope}-mysql"
  port           = 3306
  port_x         = 33060

  # Restore from a backup ("BACKUP") or a source DB system at a point in time ("PITR"); omit for a fresh DB.
  # When recovery_point is absent (null), OCI assumes the latest recoverable point.
  dynamic "source" {
    for_each = var.db_system.restore != null ? [var.db_system.restore] : []
    content {
      source_type    = source.value.source_type
      backup_id      = source.value.source_type == "BACKUP" ? source.value.backup_id : null
      db_system_id   = source.value.source_type == "PITR" ? source.value.db_system_id : null
      recovery_point = source.value.source_type == "PITR" ? source.value.recovery_point : null
    }
  }

  # Security
  encrypt_data {
    key_generation_type = "BYOK"
    key_id              = oci_kms_key.mysql.id
  }

  secure_connections {
    certificate_generation_type = "SYSTEM"
  }

  # Disabled features
  database_console {
    status = "DISABLED"
  }

  rest {
    configuration = "DISABLED"
  }

  # Backups
  backup_policy {
    is_enabled        = var.db_system.backup_enabled
    retention_in_days = var.db_system.backup_retention_days
    window_start_time = var.db_system.backup_window
    pitr_policy {
      is_enabled = var.db_system.pitr_enabled
    }
  }

  # Deletion protection
  deletion_policy {
    is_delete_protected = var.db_system.is_delete_protected
  }

  # Maintenance
  maintenance {
    window_start_time = var.db_system.maintenance_window
  }

  # Auto-expand storage
  dynamic "data_storage" {
    for_each = (
      var.db_system.max_storage_size_in_gb != null &&
      var.db_system.max_storage_size_in_gb > var.db_system.data_storage_size_in_gb
    ) ? [var.db_system.max_storage_size_in_gb] : []
    content {
      is_auto_expand_storage_enabled = true
      max_storage_size_in_gbs        = data_storage.value
    }
  }

  # Tags — core database resource additionally carries ResourceType=database.
  defined_tags = merge(local.defined_tags, var.use_defined_tags ? { "${var.tag_namespace}.ResourceType" = "database" } : {})

  depends_on = [time_sleep.iam_propagation]
}

# ==================================================================
# MySQL Read Replica
# ==================================================================
# Read-only copy of the DB system above; OCI picks placement, inherits unless overridden.

resource "oci_mysql_replica" "read" {
  count = var.read_replicas != null ? 1 : 0

  db_system_id = oci_mysql_mysql_db_system.db.id
  display_name = lower(replace("${local.base_name}-${var.scope}-mysql-replica", "_", "-"))
  description  = "${var.environment} ${var.scope} MySQL read replica"

  is_delete_protected = var.read_replicas.is_delete_protected

  # Only emit when something is overridden — an empty block would push nulls over the source.
  dynamic "replica_overrides" {
    for_each = anytrue([
      var.read_replicas.shape_name != null,
      var.read_replicas.mysql_version != null,
      var.read_replicas.configuration_id != null,
    ]) ? [var.read_replicas] : []
    content {
      shape_name       = replica_overrides.value.shape_name
      mysql_version    = replica_overrides.value.mysql_version
      configuration_id = replica_overrides.value.configuration_id
    }
  }

  defined_tags = merge(local.defined_tags, var.use_defined_tags ? { "${var.tag_namespace}.ResourceType" = "database" } : {})
}
