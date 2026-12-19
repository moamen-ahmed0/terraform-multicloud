## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.9.1 |
| <a name="requirement_time"></a> [time](#requirement\_time) | >= 0.14.2 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.9.1 |
| <a name="provider_time"></a> [time](#provider\_time) | >= 0.14.2 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_core_network_security_group.mysql](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group) | resource |
| [oci_core_network_security_group_security_rule.mysql_egress_all](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_core_network_security_group_security_rule.mysql_ingress_3306](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_core_network_security_group_security_rule.mysql_ingress_33060](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_core_network_security_group_security_rule.mysql_ingress_3306_extra](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_identity_policy.mysql](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_kms_key.mysql](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_mysql_mysql_configuration.custom](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/mysql_mysql_configuration) | resource |
| [oci_mysql_mysql_db_system.db](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/mysql_mysql_db_system) | resource |
| [oci_mysql_replica.read](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/mysql_replica) | resource |
| [oci_vault_secret.db_credentials](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [random_id.secret_suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [random_password.admin_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [time_sleep.iam_propagation](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |
| [oci_mysql_mysql_configurations.default](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/mysql_mysql_configurations) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allowed_cidrs"></a> [allowed\_cidrs](#input\_allowed\_cidrs) | Extra CIDR blocks allowed to reach the MySQL port, on top of the VCN CIDR. One NSG ingress rule is created per CIDR. | `list(string)` | `[]` | no |
| <a name="input_availability_domain"></a> [availability\_domain](#input\_availability\_domain) | Availability domain for the MySQL DB system. | `string` | n/a | yes |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where the database will be created. | `string` | n/a | yes |
| <a name="input_configurations"></a> [configurations](#input\_configurations) | MySQL system variables for a custom DB configuration (like an RDS parameter group). | <pre>list(object({<br/>    name  = string<br/>    value = string<br/>  }))</pre> | `[]` | no |
| <a name="input_db_system"></a> [db\_system](#input\_db\_system) | OCI MySQL DB system configuration. | <pre>object({<br/>    subnet_id               = string<br/>    shape_name              = optional(string, "MySQL.2")<br/>    mysql_version           = optional(string, "8.4.9")<br/>    data_storage_size_in_gb = optional(number, 50)<br/>    max_storage_size_in_gb  = optional(number, null)<br/>    is_highly_available     = optional(bool, false)<br/>    backup_enabled          = optional(bool, true)<br/>    backup_retention_days   = optional(number, 7)<br/>    backup_window           = optional(string, "01:00")<br/>    pitr_enabled            = optional(bool, true)<br/>    maintenance_window      = optional(string, "Sun 03:00")<br/>    is_delete_protected     = optional(bool, true)<br/>    restore = optional(object({<br/>      source_type    = string<br/>      backup_id      = optional(string, null)<br/>      db_system_id   = optional(string, null)<br/>      recovery_point = optional(string, null)<br/>    }), null)<br/>  })</pre> | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g., staging, prod, dev). | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_read_replicas"></a> [read\_replicas](#input\_read\_replicas) | Read-only replica of the DB system. Set to create one; omit for none.<br/>Needs a source shape of MySQL.8 or larger. Null fields inherit from the source.<br/>A delete-protected replica also blocks deleting the source DB system. | <pre>object({<br/>    is_delete_protected = optional(bool, true)<br/>    shape_name          = optional(string, null)<br/>    mysql_version       = optional(string, null)<br/>    configuration_id    = optional(string, null)<br/>  })</pre> | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | OCI region — used in IAM policy statements for object storage. | `string` | n/a | yes |
| <a name="input_scope"></a> [scope](#input\_scope) | Database name/scope identifier. | `string` | n/a | yes |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_vault_id"></a> [vault\_id](#input\_vault\_id) | OCI Vault OCID where credentials are stored. | `string` | `null` | no |
| <a name="input_vault_management_endpoint"></a> [vault\_management\_endpoint](#input\_vault\_management\_endpoint) | KMS vault management endpoint used to create the MySQL encryption key. | `string` | n/a | yes |
| <a name="input_vcn_cidr"></a> [vcn\_cidr](#input\_vcn\_cidr) | Primary CIDR block of the VCN — used to scope MySQL NSG ingress rules. | `string` | n/a | yes |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | VCN OCID — used to create the MySQL NSG. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_endpoint"></a> [database\_endpoint](#output\_database\_endpoint) | MySQL DB system private IP address. |
| <a name="output_database_hostname"></a> [database\_hostname](#output\_database\_hostname) | MySQL DB system internal FQDN (VCN DNS name). |
| <a name="output_database_identifier"></a> [database\_identifier](#output\_database\_identifier) | MySQL DB system OCID. |
| <a name="output_database_secret_id"></a> [database\_secret\_id](#output\_database\_secret\_id) | OCI Vault secret OCID that stores database credentials, host, and port. |
| <a name="output_read_replica_endpoint"></a> [read\_replica\_endpoint](#output\_read\_replica\_endpoint) | Read replica private IP address, or null when none is configured. |
| <a name="output_read_replica_identifier"></a> [read\_replica\_identifier](#output\_read\_replica\_identifier) | Read replica OCID, or null when none is configured. |
