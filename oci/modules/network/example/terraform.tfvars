# ------------------------------------------------------------------
# Network example: variable values
# ------------------------------------------------------------------

profile        = "DEFAULT"
region         = "af-casablanca-1"
environment    = "poc"
compartment_id = "ocid1.tenancy.oc1..<your-tenancy-ocid>"
vcn_cidrs      = ["10.0.0.0/16"]
# vpn_file     = "vpn.yaml"

# Cross-tenancy peering. The acceptor applies first and shares its LPG OCID;
# the requestor then sets it as peer_lpg_id.
peerings = {}

# peerings = {
#   partner = {
#     role                 = "requestor"
#     peer_tenancy_id      = "ocid1.tenancy.oc1..<acceptor>"
#     peer_lpg_id          = "ocid1.localpeeringgateway.oc1..<acceptor-lpg>"
#     peer_cidrs           = ["10.1.0.0/16"]
#     requestor_group_name = "network-admins"
#     route_table_keys     = ["private"]
#   }
# }
#
# peerings = {
#   partner = {
#     role               = "acceptor"
#     peer_tenancy_id    = "ocid1.tenancy.oc1..<requestor>"
#     peer_cidrs         = ["10.0.0.0/16"]
#     requestor_group_id = "ocid1.group.oc1..<requestor-group>"
#     route_table_keys   = ["private"]
#   }
# }
