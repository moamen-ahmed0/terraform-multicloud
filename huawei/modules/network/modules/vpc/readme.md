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
| [huaweicloud_lts_group.flow_log](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/lts_group) | resource |
| [huaweicloud_lts_stream.flow_log](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/lts_stream) | resource |
| [huaweicloud_vpc.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpc) | resource |
| [huaweicloud_vpc_flow_log.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpc_flow_log) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | tags applied to every vpc. Each merges in its own Name tag. | `map(string)` | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | environment name | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR block for the VPC, e.g. 192.168.0.0/16. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_flow_log_group_id"></a> [flow\_log\_group\_id](#output\_flow\_log\_group\_id) | ID of the LTS log group receiving flow logs. |
| <a name="output_flow_log_id"></a> [flow\_log\_id](#output\_flow\_log\_id) | ID of the VPC flow log. |
| <a name="output_flow_log_stream_id"></a> [flow\_log\_stream\_id](#output\_flow\_log\_stream\_id) | ID of the LTS log stream receiving flow logs. |
| <a name="output_vpc_cidr"></a> [vpc\_cidr](#output\_vpc\_cidr) | CIDR block of the created VPC. |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | ID of the created VPC. |
| <a name="output_vpc_name"></a> [vpc\_name](#output\_vpc\_name) | Name of the created VPC. |
