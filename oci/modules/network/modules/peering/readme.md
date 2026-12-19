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
| [oci_core_local_peering_gateway.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_local_peering_gateway) | resource |
| [oci_identity_group.requestor](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_group) | resource |
| [oci_identity_policy.acceptor](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_identity_policy.requestor](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_identity_user_group_membership.requestor](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_user_group_membership) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where the local peering gateways are created. Without tenancy\_id the requestor group and peering policies are created here too, so it must then be the tenancy OCID: OCI only accepts Define/Endorse/Admit statements in the root compartment. | `string` | n/a | yes |
| <a name="input_defined_tags"></a> [defined\_tags](#input\_defined\_tags) | Defined tags applied to this module's resources (namespace.key => value). Empty by default. | `map(string)` | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Label prefix for resources. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_peerings"></a> [peerings](#input\_peerings) | Cross-tenancy local peerings, keyed by peer name. Peer CIDRs must not overlap this VCN's CIDR. | <pre>map(object({<br/>    # requestor establishes the connection; acceptor only exposes its LPG and admits the peer.<br/>    role            = string<br/>    peer_tenancy_id = string<br/><br/>    peer_lpg_id = optional(string, null)     # requestor only, after the acceptor shares its LPG OCID<br/>    peer_cidrs  = optional(list(string), []) # peer VCN CIDRs, routed to this LPG<br/><br/>    requestor_group_name = optional(string, null) # requestor only: local group that gets the Endorse<br/>    requestor_group_id   = optional(string, null) # acceptor only: that group's OCID in the peer tenancy<br/><br/>    # requestor only: create requestor_group_name here rather than referencing an<br/>    # existing group. Use a dedicated group — endorsing Administrators hands the<br/>    # peer tenancy a path through this tenancy's admins.<br/>    create_requestor_group   = optional(bool, false)<br/>    requestor_group_user_ids = optional(list(string), []) # members of that group; whoever runs the connect must be in it<br/><br/>    create_policy = optional(bool, true)<br/>  }))</pre> | `{}` | no |
| <a name="input_tenancy_id"></a> [tenancy\_id](#input\_tenancy\_id) | Tenancy OCID. When set, the requestor group and peering policies are created in the tenancy root while compartment\_id can be a child compartment. When null, they are created in compartment\_id. | `string` | `null` | no |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | VCN OCID the local peering gateways attach to. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_lpg_ids"></a> [lpg\_ids](#output\_lpg\_ids) | Map of peer name to local peering gateway OCID. The acceptor sends this to the requestor, who sets it as peer\_lpg\_id. |
| <a name="output_peer_advertised_cidrs"></a> [peer\_advertised\_cidrs](#output\_peer\_advertised\_cidrs) | Map of peer name to the CIDRs the peer VCN advertises over the connection. |
| <a name="output_peering_status"></a> [peering\_status](#output\_peering\_status) | Map of peer name to peering status (NEW, PENDING, PEERED, REVOKED, INVALID). |
| <a name="output_requestor_group_ids"></a> [requestor\_group\_ids](#output\_requestor\_group\_ids) | Map of peer name to the requestor group OCID created here. The acceptor tenancy sets this as requestor\_group\_id. |
