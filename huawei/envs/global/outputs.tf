# ------------------------------------------------------------------
# Global: outputs
# ------------------------------------------------------------------

output "evs_kms_agency_id" {
  description = "Set this as evs_kms_agency_id in every environment."
  value       = huaweicloud_identity_agency.evs_access_kms.id
}
