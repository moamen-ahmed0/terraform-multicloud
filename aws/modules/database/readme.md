## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.75.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_rds"></a> [rds](#module\_rds) | ./modules/rds | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allowed_cidr_blocks"></a> [allowed\_cidr\_blocks](#input\_allowed\_cidr\_blocks) | Source CIDRs allowed to reach the DB port. Unused by a database that adopts its security group. | `list(string)` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g., staging, prod, dev) | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_rds_config_file"></a> [rds\_config\_file](#input\_rds\_config\_file) | Path to a YAML file containing the RDS instances map. | `string` | n/a | yes |
| <a name="input_secret_recovery_window_in_days"></a> [secret\_recovery\_window\_in\_days](#input\_secret\_recovery\_window\_in\_days) | Secrets Manager recovery window. 0 frees secret names immediately for a destroy/re-apply; 30 for prod. | `number` | `30` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Subnet ID lists keyed by network name. Pass the subnet\_ids output of the network module. | `map(list(string))` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID where databases will be created | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_arns"></a> [database\_arns](#output\_database\_arns) | ARN per database |
| <a name="output_database_endpoints"></a> [database\_endpoints](#output\_database\_endpoints) | Endpoint address per database |
| <a name="output_database_identifiers"></a> [database\_identifiers](#output\_database\_identifiers) | RDS identifier per database |
| <a name="output_database_master_usernames"></a> [database\_master\_usernames](#output\_database\_master\_usernames) | Master username per database |
| <a name="output_database_secrets"></a> [database\_secrets](#output\_database\_secrets) | Secret ARN per database. null for an adopted database — its credentials are left where they are. |
