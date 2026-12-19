# ------------------------------------------------------------------
# Network / Peering module: resources
# ------------------------------------------------------------------

# ==================================================================
# Peering — same-region cross-tenancy VCN peering (LPG)
# ==================================================================

# ==================================================================
# Locals
# ==================================================================
locals {
  defined_tags = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}

  # Groups and Define/Endorse/Admit policies only exist in the tenancy root.
  identity_compartment_id = coalesce(var.tenancy_id, var.compartment_id)

  requestors = { for k, v in var.peerings : k => v if v.role == "requestor" && v.create_policy }
  acceptors  = { for k, v in var.peerings : k => v if v.role == "acceptor" && v.create_policy }

  # Policy aliases must be bare identifiers, so drop the separators from the peer name.
  aliases = { for k, v in var.peerings : k => replace(replace(k, "-", ""), "_", "") }

  # Requestor peerings that own their group, and the memberships to attach to it.
  group_owners = { for k, v in var.peerings : k => v if v.role == "requestor" && v.create_requestor_group }

  group_members = merge([
    for k, v in local.group_owners : {
      for uid in v.requestor_group_user_ids : "${k}:${uid}" => { peer = k, user_id = uid }
    }
  ]...)
}

# ==================================================================
# Requestor Group
# ==================================================================
# The group the Endorse below grants cross-tenancy peering rights to. Dedicated
# on purpose: endorsing Administrators would hand the peer tenancy a path
# through this tenancy's admins.

resource "oci_identity_group" "requestor" {
  for_each = local.group_owners

  compartment_id = local.identity_compartment_id
  name           = each.value.requestor_group_name
  description    = "Cross-tenancy VCN peering requestor group for ${each.key}"

  defined_tags = local.defined_tags
}

# Whoever runs the LPG connect must be a member, or the Endorse does not apply.
resource "oci_identity_user_group_membership" "requestor" {
  for_each = local.group_members

  group_id = oci_identity_group.requestor[each.value.peer].id
  user_id  = each.value.user_id
}

# ==================================================================
# Local Peering Gateway
# ==================================================================
resource "oci_core_local_peering_gateway" "this" {
  for_each = var.peerings

  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "${local.base_name}-${each.key}-lpg"

  # Only the requestor establishes the connection; the acceptor just waits to be peered.
  peer_id = each.value.role == "requestor" ? each.value.peer_lpg_id : null

  defined_tags = local.defined_tags
}

# ==================================================================
# IAM Policy — requestor side
# ==================================================================
resource "oci_identity_policy" "requestor" {
  for_each = local.requestors

  compartment_id = local.identity_compartment_id
  name           = "${local.base_name}-${each.key}-peering-requestor"
  description    = "Cross-tenancy local peering with ${each.key} (requestor side)"

  statements = [
    "Define tenancy ${local.aliases[each.key]} as ${each.value.peer_tenancy_id}",
    "Endorse group ${each.value.requestor_group_name} to manage local-peering-to in tenancy ${local.aliases[each.key]}",
    # Both Endorse statements are required. `manage local-peering-to` alone is not
    # enough: ConnectLocalPeeringGateways also needs the `associate` grant, which
    # names source and target resource types explicitly. Without it the connect
    # fails 404 NotAuthorizedOrNotFound — and no broader verb covers it, not even
    # `manage all-resources`.
    "Endorse group ${each.value.requestor_group_name} to associate local-peering-gateways in compartment id ${var.compartment_id} with local-peering-gateways in tenancy ${local.aliases[each.key]}",
    "Allow group ${each.value.requestor_group_name} to manage local-peering-from in compartment id ${var.compartment_id}",
    "Allow group ${each.value.requestor_group_name} to manage virtual-network-family in compartment id ${var.compartment_id}",
  ]

  defined_tags = local.defined_tags
}

# ==================================================================
# IAM Policy — acceptor side
# ==================================================================
resource "oci_identity_policy" "acceptor" {
  for_each = local.acceptors

  compartment_id = local.identity_compartment_id
  name           = "${local.base_name}-${each.key}-peering-acceptor"
  description    = "Cross-tenancy local peering with ${each.key} (acceptor side)"

  statements = [
    "Define tenancy ${local.aliases[each.key]} as ${each.value.peer_tenancy_id}",
    "Define group ${local.aliases[each.key]}Grp as ${each.value.requestor_group_id}",
    "Admit group ${local.aliases[each.key]}Grp of tenancy ${local.aliases[each.key]} to manage local-peering-to in compartment id ${var.compartment_id}",
    # Mirrors the requestor's associate Endorse — both halves must be present or
    # the connect is refused. See the comment on the requestor policy above.
    "Admit group ${local.aliases[each.key]}Grp of tenancy ${local.aliases[each.key]} to associate local-peering-gateways in tenancy ${local.aliases[each.key]} with local-peering-gateways in compartment id ${var.compartment_id}",
  ]

  defined_tags = local.defined_tags
}
