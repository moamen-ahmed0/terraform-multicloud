## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | 1.101.0 |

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
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g. dev, test, prod) | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Huawei Cloud region | `string` | n/a | yes |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR block of the VPC | `string` | n/a | yes |
| <a name="input_vpn_shared_secrets"></a> [vpn\_shared\_secrets](#input\_vpn\_shared\_secrets) | Pre-shared keys keyed by VPN connection name. A generated backup connection shares its primary connection's PSK unless it has its own key. Omit a key to generate it automatically. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_nat_gateway_id"></a> [nat\_gateway\_id](#output\_nat\_gateway\_id) | n/a |
| <a name="output_obs_bucket_endpoint_ids"></a> [obs\_bucket\_endpoint\_ids](#output\_obs\_bucket\_endpoint\_ids) | Map containing the regional OBS gateway endpoint ID. |
| <a name="output_obs_gateway_service_id"></a> [obs\_gateway\_service\_id](#output\_obs\_gateway\_service\_id) | OBS gateway VPCEP service ID used by the network module. |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | ================================================================== Outputs ================================================================== |
| <a name="output_vpcep_endpoint_ids"></a> [vpcep\_endpoint\_ids](#output\_vpcep\_endpoint\_ids) | Map of VPCEP endpoint IDs keyed by service name. |
| <a name="output_vpcep_endpoint_ips"></a> [vpcep\_endpoint\_ips](#output\_vpcep\_endpoint\_ips) | Map of VPCEP endpoint IP addresses keyed by service name. |
| <a name="output_vpn_connection_ids"></a> [vpn\_connection\_ids](#output\_vpn\_connection\_ids) | VPN connection IDs keyed by vpn\_name. |
| <a name="output_vpn_connections"></a> [vpn\_connections](#output\_vpn\_connections) | Connection details without pre-shared keys. |
| <a name="output_vpn_gateway_id"></a> [vpn\_gateway\_id](#output\_vpn\_gateway\_id) | VPN gateway ID, or null when vpn.yaml contains no connections. |
| <a name="output_vpn_gateway_public_ip"></a> [vpn\_gateway\_public\_ip](#output\_vpn\_gateway\_public\_ip) | Master gateway EIP address. |
| <a name="output_vpn_gateway_standby_ip"></a> [vpn\_gateway\_standby\_ip](#output\_vpn\_gateway\_standby\_ip) | Standby gateway EIP address. |
| <a name="output_vpn_generated_psks"></a> [vpn\_generated\_psks](#output\_vpn\_generated\_psks) | PSKs generated for connections vpn\_shared\_secrets didn't cover. Share through a secure channel. |
| <a name="output_vpn_generated_psks_secret_name"></a> [vpn\_generated\_psks\_secret\_name](#output\_vpn\_generated\_psks\_secret\_name) | Name of the CSMS secret containing automatically generated VPN PSKs. |
