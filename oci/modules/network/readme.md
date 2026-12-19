## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | >= 4.4.2 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_flow_logs"></a> [flow\_logs](#module\_flow\_logs) | ./modules/flow-logs | n/a |
| <a name="module_peering"></a> [peering](#module\_peering) | ./modules/peering | n/a |
| <a name="module_route_tables"></a> [route\_tables](#module\_route\_tables) | ./modules/route-tables | n/a |
| <a name="module_subnets"></a> [subnets](#module\_subnets) | ./modules/subnets | n/a |
| <a name="module_vcn"></a> [vcn](#module\_vcn) | ./modules/vcn | n/a |
| <a name="module_vpn"></a> [vpn](#module\_vpn) | ./modules/vpn | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | compartment id where to create all resources | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource naming (e.g. poc, staging, prod) | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_peerings"></a> [peerings](#input\_peerings) | Same-region cross-tenancy VCN peerings, keyed by peer name. Both tenancies use this module: one side sets role = "requestor", the other role = "acceptor". Peer CIDRs must not overlap this VCN's CIDR. | <pre>map(object({<br/>    # requestor establishes the connection; acceptor only exposes its LPG and admits the peer.<br/>    role            = string<br/>    peer_tenancy_id = string<br/><br/>    peer_lpg_id = optional(string, null)     # requestor only, after the acceptor shares its LPG OCID<br/>    peer_cidrs  = optional(list(string), []) # peer VCN CIDRs, routed to this LPG<br/><br/>    requestor_group_name = optional(string, null) # requestor only: local group that gets the Endorse<br/>    requestor_group_id   = optional(string, null) # acceptor only: that group's OCID in the peer tenancy<br/><br/>    create_requestor_group   = optional(bool, false)      # requestor only: create the group here instead of referencing one<br/>    requestor_group_user_ids = optional(list(string), []) # members of that group; whoever runs the connect must be in it<br/><br/>    create_policy    = optional(bool, true)<br/>    route_table_keys = optional(list(string), ["private"]) # route tables that get the peer routes<br/>  }))</pre> | `{}` | no |
| <a name="input_subnets_file"></a> [subnets\_file](#input\_subnets\_file) | Path to the subnets YAML: `subnets`, `associations` (route table -> subnets) and optional `extra_route_tables` (name -> { nat\_gateway = true, service\_gateway = false }). | `string` | n/a | yes |
| <a name="input_tenancy_id"></a> [tenancy\_id](#input\_tenancy\_id) | Tenancy OCID. When set, the peering IAM resources (requestor group and peering policies) are created in the tenancy root while compartment\_id can be a child compartment. When null, they are created in compartment\_id, which must then be the tenancy OCID. | `string` | `null` | no |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_vault_id"></a> [vault\_id](#input\_vault\_id) | Vault OCID for the VPN proxies' SSH key secrets. Needed when the vpn file has `proxies`. | `string` | `null` | no |
| <a name="input_vault_management_endpoint"></a> [vault\_management\_endpoint](#input\_vault\_management\_endpoint) | Vault management endpoint; the VPN module creates its own KMS key there for the proxies' secrets. | `string` | `null` | no |
| <a name="input_vcn_cidrs"></a> [vcn\_cidrs](#input\_vcn\_cidrs) | The list of IPv4 CIDR blocks the VCN will use. | `list(string)` | n/a | yes |
| <a name="input_vpn_file"></a> [vpn\_file](#input\_vpn\_file) | Path to the VPN YAML: `subnets`, `route_tables` (name -> { nat\_gateway, service\_gateway, connections, subnets }) and `connections` (IPSec). Null = no VPN. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_oracle_vpn_public_ips"></a> [oracle\_vpn\_public\_ips](#output\_oracle\_vpn\_public\_ips) | Our Oracle-side VPN endpoint IPs, keyed "<peer>-<tunnel>". Send each peer their own pair. |
| <a name="output_peering_lpg_ids"></a> [peering\_lpg\_ids](#output\_peering\_lpg\_ids) | Map of peer name to local peering gateway OCID. The acceptor sends this to the requestor, who sets it as peer\_lpg\_id. |
| <a name="output_peering_requestor_group_ids"></a> [peering\_requestor\_group\_ids](#output\_peering\_requestor\_group\_ids) | Map of peer name to the requestor group OCID created by this module. The acceptor tenancy sets this as requestor\_group\_id. |
| <a name="output_peering_status"></a> [peering\_status](#output\_peering\_status) | Map of peer name to peering status (NEW, PENDING, PEERED, REVOKED, INVALID). |
| <a name="output_route_table_ids"></a> [route\_table\_ids](#output\_route\_table\_ids) | Map of route table name to OCID. |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | Map of subnet name to OCID. |
| <a name="output_vcn_id"></a> [vcn\_id](#output\_vcn\_id) | OCID of the VCN. |
| <a name="output_vpn_proxies"></a> [vpn\_proxies](#output\_vpn\_proxies) | Per VPN proxy: private IP, listen ports and the Vault secret holding its SSH private key. |
