# ------------------------------------------------------------------
# Staging: variable values
# ------------------------------------------------------------------

profile        = "DEFAULT"
region         = "<region>"
home_region    = "<home-region>"
compartment_id = "ocid1.compartment.oc1..<your-staging-compartment-ocid>"
environment    = "staging"

vcn_cidrs = ["10.10.0.0/16"]

kubernetes_version  = "v1.36.1"
boot_volume_size_gb = 50
addon_versions = {
  KubeProxy = "v1.36.1" # must match kubernetes_version
}
