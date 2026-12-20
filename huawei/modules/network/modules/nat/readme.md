## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | >= 1.101.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | >= 1.101.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_nat_gateway.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/nat_gateway) | resource |
| [huaweicloud_nat_snat_rule.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/nat_snat_rule) | resource |
| [huaweicloud_vpc_eip.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpc_eip) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | common tags for all nat resources. | `map(string)` | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Name of the environment (e.g., prod, dev, test). Used to construct resource names and tags. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name applied to the NAT gateway, shared bandwidth, and EIP. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_snat_subnet_ids"></a> [snat\_subnet\_ids](#input\_snat\_subnet\_ids) | Map of subnets (key =&gt; subnet\_id) to configure outbound SNAT rules for. | `map(string)` | `{}` | no |
| <a name="input_spec"></a> [spec](#input\_spec) | NAT gateway size: "1" (small), "2" (medium), "3" (large), "4" (extra-large). | `string` | `"1"` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Map of subnet names to subnet IDs. | `map(string)` | n/a | yes |
| <a name="input_subnet_name"></a> [subnet\_name](#input\_subnet\_name) | Subnet (a key of subnet\_ids) the NAT gateway is placed in. | `string` | `"nat-subnet"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | ID of the VPC the NAT gateway lives in. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_eip_address"></a> [eip\_address](#output\_eip\_address) | Public IP address assigned to the EIP. |
| <a name="output_eip_id"></a> [eip\_id](#output\_eip\_id) | ID of the EIP created by this module. |
| <a name="output_nat_gateway_id"></a> [nat\_gateway\_id](#output\_nat\_gateway\_id) | ID of the created NAT gateway. |
| <a name="output_nat_gateway_name"></a> [nat\_gateway\_name](#output\_nat\_gateway\_name) | Name of the created NAT gateway. |
| <a name="output_snat_rule_ids"></a> [snat\_rule\_ids](#output\_snat\_rule\_ids) | Map of snat\_rules key to the created SNAT rule ID. |
