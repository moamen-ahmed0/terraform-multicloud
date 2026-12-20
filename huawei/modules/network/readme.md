## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | >= 1.101.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.9.1, < 4.0.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | >= 1.101.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.9.1, < 4.0.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_nat"></a> [nat](#module\_nat) | ./modules/nat | n/a |
| <a name="module_subnets"></a> [subnets](#module\_subnets) | ./modules/subnets | n/a |
| <a name="module_vpc"></a> [vpc](#module\_vpc) | ./modules/vpc | n/a |
| <a name="module_vpcep"></a> [vpcep](#module\_vpcep) | ./modules/vpcep | n/a |
| <a name="module_vpn"></a> [vpn](#module\_vpn) | ./modules/vpn | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_csms_secret.vpn_generated_psks](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/csms_secret) | resource |
| [random_password.vpn_psk](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_obs_gateway_service_id"></a> [obs\_gateway\_service\_id](#input\_obs\_gateway\_service\_id) | Regional OBS gateway VPC endpoint service ID. The default is for af-north-1. | `string` | `"e3f8c008-090c-45a0-b6e1-220ce89093ff"` | no |
| <a name="input_subnet_names"></a> [subnet\_names](#input\_subnet\_names) | Which subnet (a key of the subnets file) to use for each role. | <pre>object({<br/>    nat           = optional(string, "nat-subnet")<br/>    vpc_endpoints = optional(string, "devops-subnet")<br/>  })</pre> | `{}` | no |
| <a name="input_subnets_file"></a> [subnets\_file](#input\_subnets\_file) | Path to subnets YAML configuration file. | `string` | n/a | yes |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR block for the VPC. | `string` | `"192.168.0.0/16"` | no |
| <a name="input_vpn_availability_zones"></a> [vpn\_availability\_zones](#input\_vpn\_availability\_zones) | Availability zones of the VPN gateway. The default is for af-north-1. | `list(string)` | `["af-north-1a"]` | no |
| <a name="input_vpn_file"></a> [vpn\_file](#input\_vpn\_file) | Path to VPN YAML configuration file. | `string` | n/a | yes |
| <a name="input_vpn_shared_secrets"></a> [vpn\_shared\_secrets](#input\_vpn\_shared\_secrets) | Pre-shared keys keyed by VPN connection name. A generated backup connection shares its primary connection's PSK unless it has its own key. Omit a key to generate and store it in CSMS (see output vpn\_generated\_psks). | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_nat_eip_address"></a> [nat\_eip\_address](#output\_nat\_eip\_address) | Public IP address of the EIP attached to the NAT gateway. |
| <a name="output_nat_eip_id"></a> [nat\_eip\_id](#output\_nat\_eip\_id) | ID of the EIP attached to the NAT gateway. |
| <a name="output_nat_gateway_id"></a> [nat\_gateway\_id](#output\_nat\_gateway\_id) | ID of the NAT gateway. |
| <a name="output_nat_gateway_name"></a> [nat\_gateway\_name](#output\_nat\_gateway\_name) | Name of the NAT gateway. |
| <a name="output_nat_snat_rule_ids"></a> [nat\_snat\_rule\_ids](#output\_nat\_snat\_rule\_ids) | Map of SNAT rule names to their IDs. |
| <a name="output_obs_bucket_endpoint_ids"></a> [obs\_bucket\_endpoint\_ids](#output\_obs\_bucket\_endpoint\_ids) | Map containing the regional OBS gateway endpoint ID. |
| <a name="output_obs_gateway_service_id"></a> [obs\_gateway\_service\_id](#output\_obs\_gateway\_service\_id) | OBS gateway VPCEP service ID used by the child module. |
| <a name="output_subnet_cidrs"></a> [subnet\_cidrs](#output\_subnet\_cidrs) | Map of subnet names to their CIDR blocks. |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | Map of subnet names to their IDs. |
| <a name="output_vpc_cidr"></a> [vpc\_cidr](#output\_vpc\_cidr) | CIDR block of the created VPC. |
| <a name="output_vpc_flow_log_group_id"></a> [vpc\_flow\_log\_group\_id](#output\_vpc\_flow\_log\_group\_id) | ID of the LTS log group receiving flow logs. |
| <a name="output_vpc_flow_log_id"></a> [vpc\_flow\_log\_id](#output\_vpc\_flow\_log\_id) | ID of the VPC flow log. |
| <a name="output_vpc_flow_log_stream_id"></a> [vpc\_flow\_log\_stream\_id](#output\_vpc\_flow\_log\_stream\_id) | ID of the LTS log stream receiving flow logs. |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | ID of the created VPC. |
| <a name="output_vpc_name"></a> [vpc\_name](#output\_vpc\_name) | Name of the created VPC. |
| <a name="output_vpcep_endpoint_ids"></a> [vpcep\_endpoint\_ids](#output\_vpcep\_endpoint\_ids) | Map of VPCEP endpoint IDs keyed by service name. |
| <a name="output_vpcep_endpoint_ips"></a> [vpcep\_endpoint\_ips](#output\_vpcep\_endpoint\_ips) | Map of VPCEP endpoint IP addresses keyed by service name. |
| <a name="output_vpn_connection_ids"></a> [vpn\_connection\_ids](#output\_vpn\_connection\_ids) | VPN connection IDs keyed by vpn\_name. |
| <a name="output_vpn_connections"></a> [vpn\_connections](#output\_vpn\_connections) | Connection details without pre-shared keys. |
| <a name="output_vpn_gateway_id"></a> [vpn\_gateway\_id](#output\_vpn\_gateway\_id) | VPN gateway ID, or null when vpn.yaml contains no connections. |
| <a name="output_vpn_gateway_public_ip"></a> [vpn\_gateway\_public\_ip](#output\_vpn\_gateway\_public\_ip) | Master gateway EIP address. |
| <a name="output_vpn_gateway_standby_ip"></a> [vpn\_gateway\_standby\_ip](#output\_vpn\_gateway\_standby\_ip) | Standby gateway EIP address. |
| <a name="output_vpn_generated_psks"></a> [vpn\_generated\_psks](#output\_vpn\_generated\_psks) | PSKs generated for connections vpn\_shared\_secrets didn't cover, keyed by connection name. Empty for any key you supplied. Share through a secure channel. |
| <a name="output_vpn_generated_psks_secret_name"></a> [vpn\_generated\_psks\_secret\_name](#output\_vpn\_generated\_psks\_secret\_name) | Name of the CSMS secret containing automatically generated VPN PSKs, or null when no PSKs were generated. |
