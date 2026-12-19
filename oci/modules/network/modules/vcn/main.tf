# ------------------------------------------------------------------
# Network / VCN module: resources
# ------------------------------------------------------------------

# ==================================================================
# VCN
# ==================================================================

resource "oci_core_vcn" "vcn" {
  compartment_id = var.compartment_id
  cidr_blocks    = var.vcn_cidrs
  display_name   = "${local.base_name}-vcn"
  dns_label      = "vcn"
  defined_tags   = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}
}

# ==================================================================
# Internet Gateway
# ==================================================================

resource "oci_core_internet_gateway" "igw" {
  compartment_id = var.compartment_id
  display_name   = "igw"
  vcn_id         = oci_core_vcn.vcn.id
  enabled        = true

  defined_tags = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}
}

# ==================================================================
# NAT Gateway
# ==================================================================

resource "oci_core_nat_gateway" "nat" {
  compartment_id = var.compartment_id
  display_name   = "nat"
  vcn_id         = oci_core_vcn.vcn.id

  defined_tags = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}
}

# ==================================================================
# Service Gateway
# ==================================================================

resource "oci_core_service_gateway" "sgw" {
  compartment_id = var.compartment_id
  display_name   = "sgw"
  vcn_id         = oci_core_vcn.vcn.id

  services {
    service_id = data.oci_core_services.all_oci_services.services[0].id
  }

  defined_tags = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}
}
