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

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_rds"></a> [rds](#module\_rds) | ./modules/rds | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_identity_agency.rds_autoscaling](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identity_agency) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allowed_cidr_blocks"></a> [allowed\_cidr\_blocks](#input\_allowed\_cidr\_blocks) | Allowed ingress CIDRs. | `list(string)` | `[]` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name. | `string` | n/a | yes |
| <a name="input_manage_autoscaling_agency"></a> [manage\_autoscaling\_agency](#input\_manage\_autoscaling\_agency) | Whether this stack creates the account-level RDS storage autoscaling agency when needed. | `bool` | `true` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_rds_config_file"></a> [rds\_config\_file](#input\_rds\_config\_file) | Path to rds.yaml configuration file. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Huawei Cloud region used to scope the RDS autoscaling agency policy. | `string` | n/a | yes |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Map of subnet names to IDs. | `map(string)` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | Target VPC ID. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_ids"></a> [ids](#output\_ids) | Map of instance names to RDS IDs. |
| <a name="output_instances"></a> [instances](#output\_instances) | RDS instances details map. |
| <a name="output_private_ips"></a> [private\_ips](#output\_private\_ips) | Map of instance names to private IPs. |
| <a name="output_secret_ids"></a> [secret\_ids](#output\_secret\_ids) | Map of instance names to the CSMS secret ID holding their credentials. |
| <a name="output_secret_names"></a> [secret\_names](#output\_secret\_names) | Map of instance names to the CSMS secret name holding their credentials. |
