# ------------------------------------------------------------------
# Global: tenancy-wide resources, applied once before staging and production
# ------------------------------------------------------------------

module "tagging" {
  source = "../../modules/tagging"

  compartment_id = var.tenancy_id
  tag_namespace  = var.tag_namespace
}
