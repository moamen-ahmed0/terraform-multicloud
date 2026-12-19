# ------------------------------------------------------------------
# Tagging module: resources
# ------------------------------------------------------------------

# ==================================================================
# Tagging — governance tag namespace + keys
# ==================================================================

locals {
  tag_keys = {
    Environment  = "Environment the resource belongs to (e.g. staging, prod)."
    Team         = "Owning team (e.g. platform/infrastructure)."
    ManagedBy    = "How the resource is managed (e.g. Terraform)."
    Module       = "Terraform module that created the resource (e.g. database)."
    ResourceType = "Kind of resource this is (e.g. database, compute, object-storage, etc...)."
    NodePool     = "OKE worker pool the instance belongs to (e.g. devops, workload, observability). Absent on non-OKE resources."
    Engine       = "Database or service engine (e.g. mysql, postgresql)."
  }

  # Keys that appear in cost reports.
  cost_tracking_keys = [
    "Environment",
    "Module",
    "ResourceType",
    "NodePool"
  ]

  # Enumerated keys -> their allowed values.
  tag_enums = {
    ResourceType = [
      "compute",
      "database",
      "object-storage",
      "block-volume"
    ]

    Engine = [
      "mysql",
      "postgresql"
    ]
  }
}

resource "oci_identity_tag_namespace" "this" {
  compartment_id = var.compartment_id
  name           = var.tag_namespace
  description    = "Company-wide governance tags used for cost tracking, ownership and policy."

  freeform_tags = {
    ManagedBy = "Terraform"
    Module    = "tagging"
  }
}

resource "oci_identity_tag" "this" {
  for_each = local.tag_keys

  tag_namespace_id = oci_identity_tag_namespace.this.id
  name             = each.key
  description      = each.value
  is_cost_tracking = contains(local.cost_tracking_keys, each.key)

  dynamic "validator" {
    for_each = contains(keys(local.tag_enums), each.key) ? [1] : []

    content {
      validator_type = "ENUM"
      values         = local.tag_enums[each.key]
    }
  }
}
