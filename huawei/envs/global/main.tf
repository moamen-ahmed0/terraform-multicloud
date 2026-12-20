# ------------------------------------------------------------------
# Global: account-wide resources, applied once before staging and production
# ------------------------------------------------------------------

# EVS needs this agency to encrypt disks with KMS keys. Huawei Cloud expects
# exactly this name, once per account.
resource "huaweicloud_identity_agency" "evs_access_kms" {
  name                   = "EVSAccessKMS"
  description            = "Allows EVS to use KMS keys for encrypted CCE and VM disks"
  delegated_service_name = "op_svc_evs"

  project_role {
    project = var.region
    roles   = ["KMS Administrator"]
  }
}
