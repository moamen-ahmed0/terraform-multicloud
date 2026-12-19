# ------------------------------------------------------------------
# Cloudflare Tunnel example: variable values
# Committed (no secrets here)
# ------------------------------------------------------------------

profile        = "DEFAULT"
region         = "af-casablanca-1"
environment    = "poc"
compartment_id = "ocid1.tenancy.oc1..<your-tenancy-ocid>"
vcn_cidrs      = ["10.15.0.0/16"]
