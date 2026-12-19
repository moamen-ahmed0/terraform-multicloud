# ------------------------------------------------------------------
# OKE example: variable values
# ------------------------------------------------------------------

profile                = "DEFAULT"
region                 = "af-casablanca-1"
environment            = "poc"
vcn_cidrs              = ["10.15.0.0/16"]
compartment_id         = "ocid1.tenancy.oc1..<your-tenancy-ocid>"
kubernetes_version     = "v1.36.1"
boot_volume_size_gb    = 50
node_pool_scaler_image = null # "<region>.ocir.io/<namespace>/oke/node-pool-scaler:0.1.0"

# OKE add-on pins
addon_versions = {
  KubeProxy               = "v1.36.1" # must match kubernetes_version
  CoreDNS                 = "v1.12.2-fips-4"
  OciVcnIpNative          = "v3.2.0"
  CertManager             = "v1.20.3"
  KubernetesMetricsServer = "v0.8.0+260417"
  ClusterAutoscaler       = "v1.34.3"
}
