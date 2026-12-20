## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | 1.17.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | 6.75.0 |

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
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g. Staging, Prod) | `string` | n/a | yes |
| <a name="input_profile"></a> [profile](#input\_profile) | AWS CLI profile. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region, e.g. "eu-central-1". | `string` | n/a | yes |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR block for the VPC | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_arns"></a> [database\_arns](#output\_database\_arns) | ARN for each database |
| <a name="output_database_endpoints"></a> [database\_endpoints](#output\_database\_endpoints) | Endpoint address for each database |
| <a name="output_database_identifiers"></a> [database\_identifiers](#output\_database\_identifiers) | RDS identifier for each database |
| <a name="output_database_secrets"></a> [database\_secrets](#output\_database\_secrets) | Secret ARN for each database (key = YAML key) |
