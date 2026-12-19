# ------------------------------------------------------------------
# Network / Subnets module: resources
# ------------------------------------------------------------------

# ==================================================================
# Security Lists — one for private subnets, one for public.
# ==================================================================

# Private: TCP from VCN + ICMP PMTUD (type 3/4) from internet + all egress.
resource "oci_core_security_list" "private" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "${local.base_name}-private-security-list"
  defined_tags   = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}

  ingress_security_rules {
    description = "TCP from VCN"
    protocol    = "6"
    source      = var.vcn_cidrs[0]
    source_type = "CIDR_BLOCK"
    stateless   = false
  }

  # Path MTU Discovery — needed for outbound traffic via NAT
  ingress_security_rules {
    description = "ICMP Path MTU Discovery from internet"
    protocol    = "1"
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false
    icmp_options {
      type = 3
      code = 4
    }
  }

  egress_security_rules {
    description      = "Allow all egress"
    protocol         = "all"
    destination      = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"
    stateless        = false
  }
}

# Public: TCP from VCN + HTTP(80)/HTTPS(443) from internet + ICMP PMTUD (type 3/4) from internet + all egress.
resource "oci_core_security_list" "public" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "${local.base_name}-public-security-list"
  defined_tags   = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}

  ingress_security_rules {
    description = "TCP from VCN"
    protocol    = "6"
    source      = var.vcn_cidrs[0]
    source_type = "CIDR_BLOCK"
    stateless   = false
  }

  ingress_security_rules {
    description = "HTTP from internet"
    protocol    = "6"
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false
    tcp_options {
      min = 80
      max = 80
    }
  }

  ingress_security_rules {
    description = "HTTPS from internet"
    protocol    = "6"
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false
    tcp_options {
      min = 443
      max = 443
    }
  }

  # Path MTU Discovery — keep, important for correct TCP behavior
  ingress_security_rules {
    description = "ICMP Path MTU Discovery from internet"
    protocol    = "1"
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false
    icmp_options {
      type = 3
      code = 4
    }
  }

  egress_security_rules {
    description      = "Allow all egress"
    protocol         = "all"
    destination      = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"
    stateless        = false
  }
}

# ==================================================================
# Subnet
# ==================================================================

resource "oci_core_subnet" "this" {
  for_each = var.subnets

  display_name               = each.key
  compartment_id             = var.compartment_id
  vcn_id                     = var.vcn_id
  cidr_block                 = each.value.cidr_block
  dns_label                  = each.value.dns_label
  prohibit_public_ip_on_vnic = each.value.is_private

  route_table_id    = each.value.route_table_id
  dhcp_options_id   = var.dhcp_options_id
  security_list_ids = each.value.is_private ? [oci_core_security_list.private.id] : [oci_core_security_list.public.id]

  defined_tags = length(var.defined_tags) > 0 ? merge(var.defined_tags) : {}

  lifecycle {
    create_before_destroy = true
  }
}
