## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.75.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.9.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.75.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.9.1 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_db_instance.db](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance) | resource |
| [aws_db_option_group.custom](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_option_group) | resource |
| [aws_db_parameter_group.custom](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_parameter_group) | resource |
| [aws_db_subnet_group.subnet_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_subnet_group) | resource |
| [aws_secretsmanager_secret.rds_credentials](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.rds_credentials](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws_security_group.rds_security_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [random_password.master_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_adopt"></a> [adopt](#input\_adopt) | Overrides for a database that already exists. Empty means greenfield: every name computed, every supporting resource created. | <pre>object({<br/>    # ForceNew — a wrong value destroys the database and builds an empty one.<br/>    identifier = optional(string, null)<br/><br/>    # Defaults to "<environment>_admin".<br/>    master_username = optional(string, null)<br/><br/>    # false: no random password, no secret, nothing that could reset the live<br/>    # credentials. Required when adopting a database this module never built.<br/>    manage_master_password = optional(bool, true)<br/><br/>    # Attach an object that already exists instead of creating one. The only<br/>    # way to attach a group shared by more than one database. An adopted group<br/>    # is attached as-is, so `parameters` / `options` alongside are ignored.<br/>    subnet_group_name    = optional(string, null)<br/>    parameter_group_name = optional(string, null)<br/>    option_group_name    = optional(string, null)<br/>    security_group_ids   = optional(list(string), null)<br/>  })</pre> | `{}` | no |
| <a name="input_allowed_cidr_blocks"></a> [allowed\_cidr\_blocks](#input\_allowed\_cidr\_blocks) | Source CIDRs allowed to reach the DB port (e.g. the VPC CIDR). No default on purpose — the caller must decide. | `list(string)` | n/a | yes |
| <a name="input_db_instance"></a> [db\_instance](#input\_db\_instance) | RDS instance configuration | <pre>object({<br/>    engine                      = string<br/>    engine_version              = string<br/>    instance_class              = string<br/>    allocated_storage           = number<br/>    storage_type                = optional(string, "gp2")<br/>    max_allocated_storage       = optional(number, 0)<br/>    storage_encrypted           = optional(bool, true)<br/>    multi_az                    = optional(bool, false)<br/>    deletion_protection         = optional(bool, true)<br/>    backup_retention_period     = optional(number, 7)<br/>    backup_window               = optional(string, null)<br/>    copy_tags_to_snapshot       = optional(bool, false)<br/>    skip_final_snapshot         = optional(bool, false)<br/>    final_snapshot_identifier   = optional(string, null)<br/>    snapshot_id                 = optional(string, null)<br/>    allow_major_version_upgrade = optional(bool, true)<br/>    auto_minor_version_upgrade  = optional(bool, false)<br/>    apply_immediately           = optional(bool, true)<br/>    maintenance_window          = optional(string, "sat:02:00-sat:03:00")<br/>  })</pre> | n/a | yes |
| <a name="input_egress_cidr_blocks"></a> [egress\_cidr\_blocks](#input\_egress\_cidr\_blocks) | Destinations the instance may reach on the DB port, e.g. the source it replicates from. Empty leaves egress unmanaged. | `list(string)` | `[]` | no |
| <a name="input_enabled_cloudwatch_logs_exports"></a> [enabled\_cloudwatch\_logs\_exports](#input\_enabled\_cloudwatch\_logs\_exports) | Log types to export. null uses the engine defaults; an explicit list replaces them, so [] disables exports. | `list(string)` | `null` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g., staging, prod, dev) | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_options"></a> [options](#input\_options) | List of options to add to the custom option group (e.g. MARIADB\_AUDIT\_PLUGIN, MEMCACHED). | <pre>list(object({<br/>    option_name = string<br/>    port        = optional(number, null)<br/>    option_settings = optional(list(object({<br/>      name  = string<br/>      value = string<br/>    })), [])<br/>  }))</pre> | `[]` | no |
| <a name="input_parameters"></a> [parameters](#input\_parameters) | List of DB parameters to set in the custom parameter group. | <pre>list(object({<br/>    name         = string<br/>    value        = string<br/>    apply_method = optional(string, "pending-reboot")<br/>  }))</pre> | `[]` | no |
| <a name="input_scope"></a> [scope](#input\_scope) | Database name. Feeds the identifier, the secret path and the tags. NOT the master username — that is derived from environment. | `string` | n/a | yes |
| <a name="input_secret_recovery_window_in_days"></a> [secret\_recovery\_window\_in\_days](#input\_secret\_recovery\_window\_in\_days) | Secrets Manager recovery window. 0 frees the secret name immediately so a destroy/re-apply can reuse it; 30 for prod. | `number` | `30` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | List of subnet IDs for the database subnet group | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Extra tags on every resource of this database. Overrides a default tag with the same key. | `map(string)` | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID where the database will be created | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_arn"></a> [database\_arn](#output\_database\_arn) | RDS instance ARN |
| <a name="output_database_endpoint"></a> [database\_endpoint](#output\_database\_endpoint) | RDS instance endpoint |
| <a name="output_database_identifier"></a> [database\_identifier](#output\_database\_identifier) | RDS instance identifier |
| <a name="output_database_port"></a> [database\_port](#output\_database\_port) | RDS instance port |
| <a name="output_master_username"></a> [master\_username](#output\_master\_username) | RDS master username |
| <a name="output_parameter_group_name"></a> [parameter\_group\_name](#output\_parameter\_group\_name) | Parameter group attached: created here, adopted, or the engine default |
| <a name="output_secret_arn"></a> [secret\_arn](#output\_secret\_arn) | Credentials secret ARN. null for an adopted database — its credentials are left where they are. |
| <a name="output_security_group_ids"></a> [security\_group\_ids](#output\_security\_group\_ids) | Security groups attached, created here or adopted |
| <a name="output_subnet_group_name"></a> [subnet\_group\_name](#output\_subnet\_group\_name) | Subnet group attached, created here or adopted |
