# ------------------------------------------------------------------
# Database module: resources
# ------------------------------------------------------------------

# ==================================================================
# Data Sources
# ==================================================================

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_id
}

# ==================================================================
# MySQL Module
# ==================================================================

module "mysql" {
  source = "./mysql"

  for_each = try(yamldecode(file(var.database_config_file)).mysql, {})

  scope                     = each.value.scope
  environment               = var.environment
  name_prefix               = var.name_prefix
  compartment_id            = var.compartment_id
  vault_id                  = var.vault_id
  vault_management_endpoint = var.vault_management_endpoint
  region                    = var.region
  availability_domain       = data.oci_identity_availability_domains.ads.availability_domains[0].name
  vcn_id                    = var.vcn_id
  vcn_cidr                  = var.vcn_cidr
  configurations            = try(each.value.configurations, [])
  allowed_cidrs             = try(each.value.allowed_cidrs, [])
  read_replicas             = try(each.value.read_replicas, null)
  use_defined_tags          = var.use_defined_tags
  tag_namespace             = var.tag_namespace

  db_system = {
    subnet_id               = var.subnet_ids[each.value.subnet_id]
    shape_name              = try(each.value.shape_name, null)
    mysql_version           = try(each.value.mysql_version, null)
    data_storage_size_in_gb = try(each.value.storage, null)
    max_storage_size_in_gb  = try(each.value.max_storage, null)
    is_highly_available     = try(each.value.is_highly_available, null)
    backup_enabled          = try(each.value.backup_enabled, null)
    backup_retention_days   = try(each.value.backup_retention_days, null)
    backup_window           = try(each.value.backup_window, null)
    pitr_enabled            = try(each.value.pitr_enabled, null)
    maintenance_window      = try(each.value.maintenance_window, null)
    is_delete_protected     = try(each.value.is_delete_protected, null)
    restore                 = try(each.value.restore, null)
  }
}

# ==================================================================
# PostgreSQL Module
# ==================================================================

module "postgresql" {
  source = "./postgresql"

  for_each = try(yamldecode(file(var.database_config_file)).postgresql, {})

  scope                     = each.value.scope
  environment               = var.environment
  name_prefix               = var.name_prefix
  compartment_id            = var.compartment_id
  vault_id                  = var.vault_id
  vault_management_endpoint = var.vault_management_endpoint
  availability_domain       = data.oci_identity_availability_domains.ads.availability_domains[0].name
  vcn_id                    = var.vcn_id
  vcn_cidr                  = var.vcn_cidr
  configurations            = try(each.value.configurations, [])
  allowed_cidrs             = try(each.value.allowed_cidrs, [])
  use_defined_tags          = var.use_defined_tags
  tag_namespace             = var.tag_namespace

  db_system = {
    subnet_id                   = var.subnet_ids[each.value.subnet_id]
    shape                       = try(each.value.shape, null)
    db_version                  = try(each.value.db_version, null)
    instance_count              = try(each.value.instance_count, null)
    instance_ocpu_count         = try(each.value.ocpus, null)
    instance_memory_size_in_gbs = try(each.value.memory_gbs, null)
    storage_gbs                 = try(each.value.storage_gbs, 200)
    backup_enabled              = try(each.value.backup_enabled, null)
    backup_retention_days       = try(each.value.backup_retention_days, null)
    backup_window               = try(each.value.backup_window, null)
    pitr_enabled                = try(each.value.pitr_enabled, true)
    maintenance_window          = try(each.value.maintenance_window, null)
    restore                     = try(each.value.restore, null)
  }
}
