## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | >= 1.101.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.9.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | >= 1.101.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.9.1 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_csms_secret.rds_credentials](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/csms_secret) | resource |
| [huaweicloud_kms_key.rds_key](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/kms_key) | resource |
| [huaweicloud_networking_secgroup.rds](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/networking_secgroup) | resource |
| [huaweicloud_networking_secgroup_rule.rds_egress](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/networking_secgroup_rule) | resource |
| [huaweicloud_networking_secgroup_rule.rds_ingress](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/networking_secgroup_rule) | resource |
| [huaweicloud_rds_instance.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/rds_instance) | resource |
| [huaweicloud_rds_parametergroup.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/rds_parametergroup) | resource |
| [huaweicloud_rds_sql_audit.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/rds_sql_audit) | resource |
| [random_id.rds_key_alias](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [random_password.master_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [terraform_data.parameters](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [huaweicloud_availability_zones.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/availability_zones) | data source |
| [huaweicloud_rds_parametergroups.default](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/rds_parametergroups) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allowed_cidr_blocks"></a> [allowed\_cidr\_blocks](#input\_allowed\_cidr\_blocks) | Allowed ingress CIDRs. | `list(string)` | `[]` | no |
| <a name="input_availability_zones"></a> [availability\_zones](#input\_availability\_zones) | Explicit list of availability zones. | `list(string)` | `null` | no |
| <a name="input_db_instance"></a> [db\_instance](#input\_db\_instance) | RDS instance configuration. | <pre>object({<br/>    engine                     = string<br/>    engine_version             = string<br/>    flavor                     = string<br/>    allocated_storage          = number<br/>    max_allocated_storage      = optional(number, 0)<br/>    multi_az                   = optional(bool, false)<br/>    time_zone                  = optional(string, "UTC+03:00")<br/>    backup_retention_days      = optional(number, 7)<br/>    backup_window              = optional(string, "02:00-03:00")<br/>    auto_minor_version_upgrade = optional(bool, false)<br/>    maintenance_window         = optional(string, null)<br/>    lower_case_table_names     = optional(string, "0")<br/>    binlog_retention_hours     = optional(number, null)<br/>  })</pre> | n/a | yes |
| <a name="input_egress_cidr_blocks"></a> [egress\_cidr\_blocks](#input\_egress\_cidr\_blocks) | Destinations the instance may reach on the DB port, e.g. the source of a replica. | `list(string)` | `[]` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment prefix. | `string` | n/a | yes |
| <a name="input_ha_replication_mode"></a> [ha\_replication\_mode](#input\_ha\_replication\_mode) | HA replication mode override. MySQL: async/semisync, PostgreSQL: async/sync. Only valid when multi\_az is true. | `string` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | RDS instance logical name. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_parameters"></a> [parameters](#input\_parameters) | Engine parameter overrides, applied through a parameter template. Removing an entry resets it to the engine default. | <pre>list(object({<br/>    name  = string<br/>    value = string<br/>  }))</pre> | `[]` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID. | `string` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | RDS instance ID. |
| <a name="output_name"></a> [name](#output\_name) | RDS instance name. |
| <a name="output_port"></a> [port](#output\_port) | RDS database port. |
| <a name="output_private_ip"></a> [private\_ip](#output\_private\_ip) | RDS private IP address(es). |
| <a name="output_secret_id"></a> [secret\_id](#output\_secret\_id) | CSMS secret ID holding the database credentials. |
| <a name="output_secret_name"></a> [secret\_name](#output\_secret\_name) | CSMS secret name holding the database credentials. |
| <a name="output_status"></a> [status](#output\_status) | RDS instance status. |
