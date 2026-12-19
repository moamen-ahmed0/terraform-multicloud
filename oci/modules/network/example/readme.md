## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | 10.0.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_network"></a> [network](#module\_network) | ../ | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | n/a | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | n/a | `string` | n/a | yes |
| <a name="input_peerings"></a> [peerings](#input\_peerings) | n/a | <pre>map(object({<br/>    role                 = string<br/>    peer_tenancy_id      = string<br/>    peer_lpg_id          = optional(string, null)<br/>    peer_cidrs           = optional(list(string), [])<br/>    requestor_group_name = optional(string, null)<br/>    requestor_group_id   = optional(string, null)<br/>    create_policy        = optional(bool, true)<br/>    route_table_keys     = optional(list(string), ["private"])<br/>  }))</pre> | `{}` | no |
| <a name="input_profile"></a> [profile](#input\_profile) | n/a | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | n/a | `string` | n/a | yes |
| <a name="input_vcn_cidrs"></a> [vcn\_cidrs](#input\_vcn\_cidrs) | n/a | `list(string)` | n/a | yes |
| <a name="input_vpn_file"></a> [vpn\_file](#input\_vpn\_file) | n/a | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_peering_lpg_ids"></a> [peering\_lpg\_ids](#output\_peering\_lpg\_ids) | n/a |
| <a name="output_peering_status"></a> [peering\_status](#output\_peering\_status) | n/a |
| <a name="output_route_table_ids"></a> [route\_table\_ids](#output\_route\_table\_ids) | n/a |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | n/a |
| <a name="output_vcn_id"></a> [vcn\_id](#output\_vcn\_id) | n/a |
