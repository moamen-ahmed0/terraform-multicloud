## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | >= 1.101.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | >= 1.101.0 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_vpcep_endpoint.obs_gateway](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpcep_endpoint) | resource |
| [huaweicloud_vpcep_endpoint.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpcep_endpoint) | resource |
| [terraform_data.validate_required_services](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [huaweicloud_vpcep_public_services.required](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/vpcep_public_services) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | Tags applied to every endpoint. Each merges in its own Name tag. | `map(string)` | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Name of the environment (e.g., prod, dev, test). Used to construct resource names and tags. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_obs_gateway_service_id"></a> [obs\_gateway\_service\_id](#input\_obs\_gateway\_service\_id) | Regional OBS gateway VPC endpoint service ID. The default is for af-north-1. | `string` | `"e3f8c008-090c-45a0-b6e1-220ce89093ff"` | no |
| <a name="input_required_services"></a> [required\_services](#input\_required\_services) | VPCEP services that must resolve before Terraform can proceed. Other supported services are created when available. | `set(string)` | `["swr"]` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Map of subnet names to subnet IDs. | `map(string)` | n/a | yes |
| <a name="input_subnet_name"></a> [subnet\_name](#input\_subnet\_name) | Subnet (a key of subnet\_ids) the interface endpoints are placed in. | `string` | `"devops-subnet"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | ID of the VPC where the endpoints will be created. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_endpoint_ids"></a> [endpoint\_ids](#output\_endpoint\_ids) | Map of non-OBS VPCEP endpoint IDs keyed by service name. |
| <a name="output_endpoint_ips"></a> [endpoint\_ips](#output\_endpoint\_ips) | Map of interface VPCEP IP addresses keyed by service name. Gateway endpoints do not have an IP address. |
| <a name="output_obs_bucket_endpoint_ids"></a> [obs\_bucket\_endpoint\_ids](#output\_obs\_bucket\_endpoint\_ids) | Map containing the regional OBS gateway endpoint ID. The legacy map key is retained for state compatibility. |
| <a name="output_obs_gateway_service_id"></a> [obs\_gateway\_service\_id](#output\_obs\_gateway\_service\_id) | Hard-coded UUID of the regional OBS gateway VPCEP service. |
| <a name="output_service_ids"></a> [service\_ids](#output\_service\_ids) | Map of Huawei public service IDs used to create the endpoints. |
