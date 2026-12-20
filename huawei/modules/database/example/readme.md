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
| <a name="module_database"></a> [database](#module\_database) | ../ | n/a |
| <a name="module_network"></a> [network](#module\_network) | ../../network | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Short environment label used as a naming prefix for all resources (e.g. 'dev', 'test', 'prod'). | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | HuaweiCloud region to deploy resources into (e.g. 'af-north-1' for Africa). | `string` | n/a | yes |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR block assigned to the VPC (e.g. '192.168.0.0/16'). Used by the Network module and also as the allowed ingress CIDR for RDS security groups. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database1_endpoint"></a> [database1\_endpoint](#output\_database1\_endpoint) | The private IP address of database1. |
| <a name="output_database2_endpoint"></a> [database2\_endpoint](#output\_database2\_endpoint) | The private IP address of database2. |
| <a name="output_database_instances"></a> [database\_instances](#output\_database\_instances) | Details of created RDS database instances (id, name, private\_ip, status, port). |
| <a name="output_database_private_ips"></a> [database\_private\_ips](#output\_database\_private\_ips) | Map of database instance keys to private IP addresses. |
| <a name="output_database_secret_ids"></a> [database\_secret\_ids](#output\_database\_secret\_ids) | Map of database instance keys to the CSMS secret ID holding their credentials. |
