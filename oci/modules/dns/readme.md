## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_core_network_security_group.dns_listener](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group) | resource |
| [oci_core_network_security_group_security_rule.dns_ingress](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_dns_resolver.vcn](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/dns_resolver) | resource |
| [oci_dns_resolver_endpoint.listener](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/dns_resolver_endpoint) | resource |
| [oci_dns_rrset.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/dns_rrset) | resource |
| [oci_dns_view.private](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/dns_view) | resource |
| [oci_dns_zone.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/dns_zone) | resource |
| [oci_core_vcn.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/core_vcn) | data source |
| [oci_core_vcn_dns_resolver_association.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/core_vcn_dns_resolver_association) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where DNS zones are created | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in tags | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_resolver_endpoint_subnet_id"></a> [resolver\_endpoint\_subnet\_id](#input\_resolver\_endpoint\_subnet\_id) | Subnet OCID for a DNS listening endpoint, so clients outside the VCN (over a tunnel or VPN) can resolve the PRIVATE zones. Leave null when only in-VCN workloads need them. | `string` | `null` | no |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | VCN OCID whose default resolver the private view is attached to — this is what makes `scope: PRIVATE` zones resolve inside the VCN. Required when the zones file declares any PRIVATE zone; leave null when every zone is GLOBAL. | `string` | `null` | no |
| <a name="input_zones_file"></a> [zones\_file](#input\_zones\_file) | Path to a YAML file with a top-level `zones:` list describing the zones and their records. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_dns_listener_ip"></a> [dns\_listener\_ip](#output\_dns\_listener\_ip) | IP of the DNS listening endpoint — point external clients' DNS at this. Null when no endpoint is created. |
| <a name="output_private_view_id"></a> [private\_view\_id](#output\_private\_view\_id) | OCID of the private view holding the PRIVATE zones — null when the zones file declares none. |
| <a name="output_rrset_ids"></a> [rrset\_ids](#output\_rrset\_ids) | Map of RRSet key ("<zone>::<name>::<type>") to RRSet OCID. |
| <a name="output_zone_ids"></a> [zone\_ids](#output\_zone\_ids) | Map of zone (domain) name to zone OCID. |
| <a name="output_zone_nameservers"></a> [zone\_nameservers](#output\_zone\_nameservers) | Map of zone name to its assigned NS hostnames — set these at your registrar. |
