## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | >= 4.4.2 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |
| <a name="provider_tls"></a> [tls](#provider\_tls) | >= 4.4.2 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_core_cpe.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_cpe) | resource |
| [oci_core_drg.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_drg) | resource |
| [oci_core_drg_attachment.vcn](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_drg_attachment) | resource |
| [oci_core_instance.proxy](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_instance) | resource |
| [oci_core_ipsec.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_ipsec) | resource |
| [oci_core_ipsec_connection_tunnel_management.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_ipsec_connection_tunnel_management) | resource |
| [oci_core_route_table.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_route_table) | resource |
| [oci_core_subnet.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_subnet) | resource |
| [oci_kms_key.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_logging_log.ipsec](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/logging_log) | resource |
| [oci_logging_log_group.vpn](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/logging_log_group) | resource |
| [oci_vault_secret.proxy_ssh](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [tls_private_key.proxy](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |
| [oci_core_images.os](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/core_images) | data source |
| [oci_core_ipsec_connection_tunnels.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/core_ipsec_connection_tunnels) | data source |
| [oci_identity_availability_domain.ad](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/identity_availability_domain) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where the VPN resources are created. | `string` | n/a | yes |
| <a name="input_connections"></a> [connections](#input\_connections) | Site-to-site IPSec connections, keyed by peer name (e.g. "partner"). Peer CIDRs must not overlap the VCN CIDR. | <pre>map(object({<br/>    # ---- From the integration ----<br/>    cpe_ip_address       = string                     # their public VPN endpoint<br/>    cpe_local_identifier = optional(string)           # their IKE identifier, when the device is behind NAT; default: cpe_ip_address<br/>    static_routes        = optional(list(string), []) # their CIDRs; unused under POLICY but OCI still requires at least one<br/><br/>    # ---- Optional ----<br/>    tunnel_names = optional(list(string), ["tunnel-1", "tunnel-2"])<br/><br/>    # ---- Crypto: must match the integration's phase 1 / phase 2 sheet ----<br/>    ike_version = optional(string, "V2")     # V1 | V2<br/>    routing     = optional(string, "STATIC") # STATIC | POLICY<br/><br/>    phase_one = optional(object({<br/>      encryption_algorithm     = string           # AES_128_CBC | AES_192_CBC | AES_256_CBC<br/>      authentication_algorithm = string           # SHA1_96 | SHA2_256 | SHA2_384<br/>      dh_group                 = string           # GROUP2 | GROUP5 | GROUP14 | GROUP19 | GROUP20 | GROUP24<br/>      lifetime                 = optional(number) # seconds; default 28800, max 36000<br/>    }), null)<br/><br/>    phase_two = optional(object({<br/>      encryption_algorithm     = string                 # AES_*_CBC | AES_*_GCM<br/>      authentication_algorithm = optional(string, null) # HMAC_SHA1_128 | HMAC_SHA2_256_128 | HMAC_SHA2_384_192; null with GCM<br/>      dh_group                 = optional(string, null) # required when pfs_enabled<br/>      pfs_enabled              = optional(bool, true)<br/>      lifetime                 = optional(number) # seconds; default 3600, max 14400<br/>    }), null)<br/><br/>    # Traffic selectors, required when routing = "POLICY"<br/>    encryption_domain = optional(object({<br/>      oracle_traffic_selector = list(string) # ours<br/>      cpe_traffic_selector    = list(string) # theirs<br/>    }), null)<br/>  }))</pre> | `{}` | no |
| <a name="input_defined_tags"></a> [defined\_tags](#input\_defined\_tags) | Defined tags applied to this module's resources (namespace.key => value). Empty by default. | `map(string)` | `{}` | no |
| <a name="input_dhcp_options_id"></a> [dhcp\_options\_id](#input\_dhcp\_options\_id) | DHCP options OCID for the VPN subnets. | `string` | `null` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Label prefix for resources. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_proxies"></a> [proxies](#input\_proxies) | nginx TCP proxies in the VPN subnets, keyed by name. | <pre>map(object({<br/>    subnet     = string           # a VPN subnet name<br/>    private_ip = optional(string) # fixed IP; default: OCI picks<br/>    forwards = list(object({<br/>      listen = number # port nginx listens on<br/>      target = string # host:port through the tunnel<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_proxy_allowed_cidrs"></a> [proxy\_allowed\_cidrs](#input\_proxy\_allowed\_cidrs) | Client CIDRs allowed through the proxies (nginx allow list). | `list(string)` | `[]` | no |
| <a name="input_proxy_nginx_version"></a> [proxy\_nginx\_version](#input\_proxy\_nginx\_version) | nginx version installed on the proxies from the nginx.org stable repo, then version-locked. Only applies at instance creation. | `string` | `"1.30.7"` | no |
| <a name="input_route_tables"></a> [route\_tables](#input\_route\_tables) | VPN route tables, keyed by name. | <pre>map(object({<br/>    connections = list(string) # DRG route to each connection's static_routes<br/>    gateway_rules = list(object({<br/>      description       = optional(string)<br/>      destination       = string<br/>      destination_type  = string<br/>      network_entity_id = string<br/>    }))<br/>    peering_rules = list(object({<br/>      description       = optional(string)<br/>      destination       = string<br/>      destination_type  = string<br/>      network_entity_id = string<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_security_list_id"></a> [security\_list\_id](#input\_security\_list\_id) | Security list OCID for the VPN subnets. | `string` | `null` | no |
| <a name="input_subnets"></a> [subnets](#input\_subnets) | VPN subnets (private), keyed by name. | <pre>map(object({<br/>    cidr_block  = string<br/>    dns_label   = string<br/>    route_table = string<br/>  }))</pre> | `{}` | no |
| <a name="input_vault_id"></a> [vault\_id](#input\_vault\_id) | Vault OCID for the proxies' SSH private key secrets. | `string` | `null` | no |
| <a name="input_vault_management_endpoint"></a> [vault\_management\_endpoint](#input\_vault\_management\_endpoint) | Vault management endpoint; the module creates its own KMS key there for the proxies' secrets. | `string` | `null` | no |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | VCN OCID to attach the DRG to. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cpe_ids"></a> [cpe\_ids](#output\_cpe\_ids) | Map of connection name to CPE OCID. |
| <a name="output_drg_id"></a> [drg\_id](#output\_drg\_id) | OCID of the DRG, or null when no connections are defined. Use as network\_entity\_id in route rules. |
| <a name="output_ipsec_ids"></a> [ipsec\_ids](#output\_ipsec\_ids) | Map of connection name to IPSec connection OCID. |
| <a name="output_proxies"></a> [proxies](#output\_proxies) | Per proxy: private IP, listen ports and the Vault secret holding its SSH private key. |
| <a name="output_route_table_ids"></a> [route\_table\_ids](#output\_route\_table\_ids) | Map of VPN route table name to OCID. |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | Map of VPN subnet name to OCID. |
| <a name="output_tunnel_info"></a> [tunnel\_info](#output\_tunnel\_info) | Per-connection tunnel details to hand to the integration: OCI's public tunnel IPs<br/>and the CPE OCID used to download device config. Shared secrets are NOT here —<br/>fetch them with `oci network ip-sec-psk get` and send over a secure channel. |
| <a name="output_tunnels"></a> [tunnels](#output\_tunnels) | Per-tunnel detail to hand to the integration: OCI's public endpoint IP for each<br/>of the two tunnels, plus the negotiated crypto and live status. Shared secrets<br/>are NOT here — read them with `oci network ip-sec-psk get` and send over a<br/>secure channel. |
