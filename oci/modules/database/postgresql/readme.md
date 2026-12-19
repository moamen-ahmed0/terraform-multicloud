## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.9.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.9.1 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_core_network_security_group.postgresql](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group) | resource |
| [oci_core_network_security_group_security_rule.postgresql_egress_all](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_core_network_security_group_security_rule.postgresql_ingress_5432](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_core_network_security_group_security_rule.postgresql_ingress_5432_extra](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_kms_key.postgresql](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_psql_configuration.custom](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/psql_configuration) | resource |
| [oci_psql_db_system.db](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/psql_db_system) | resource |
| [oci_vault_secret.db_credentials](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [random_id.secret_suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [random_password.admin_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [oci_psql_db_system_connection_detail.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/psql_db_system_connection_detail) | data source |
| [oci_psql_default_configurations.default](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/psql_default_configurations) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allowed_cidrs"></a> [allowed\_cidrs](#input\_allowed\_cidrs) | Extra CIDR blocks allowed to reach the PostgreSQL port, on top of the VCN CIDR. One NSG ingress rule is created per CIDR. | `list(string)` | `[]` | no |
| <a name="input_availability_domain"></a> [availability\_domain](#input\_availability\_domain) | Availability domain for the PostgreSQL DB system. | `string` | n/a | yes |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where the database will be created. | `string` | n/a | yes |
| <a name="input_configurations"></a> [configurations](#input\_configurations) | PostgreSQL configuration parameter overrides, list of { name, value } (like an RDS parameter group). When set, a custom oci\_psql\_configuration is created and attached to the DB system. | <pre>list(object({<br/>    name  = string<br/>    value = string<br/>  }))</pre> | `[]` | no |
| <a name="input_db_system"></a> [db\_system](#input\_db\_system) | OCI PostgreSQL DB system configuration. | <pre>object({<br/>    subnet_id                   = string<br/>    shape                       = optional(string, "VM.Standard.E6.Flex")<br/>    db_version                  = optional(string, "17")<br/>    instance_count              = optional(number, 1)<br/>    instance_ocpu_count         = optional(number, 2)<br/>    instance_memory_size_in_gbs = optional(number, 16)<br/>    storage_gbs                 = optional(number, 200)<br/>    backup_enabled              = optional(bool, true)<br/>    backup_retention_days       = optional(number, 14)<br/>    backup_window               = optional(string, "02:00")<br/>    pitr_enabled                = optional(bool, true)<br/>    maintenance_window          = optional(string, "SUN 03:00")<br/>    restore = optional(object({<br/>      source_type     = string<br/>      backup_id       = optional(string, null)<br/>      db_system_id    = optional(string, null)<br/>      time_to_restore = optional(string, null)<br/>    }), null)<br/>  })</pre> | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g., staging, prod, dev). | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_scope"></a> [scope](#input\_scope) | Database name/scope identifier. | `string` | n/a | yes |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_vault_id"></a> [vault\_id](#input\_vault\_id) | OCI Vault OCID where credentials are stored. | `string` | `null` | no |
| <a name="input_vault_management_endpoint"></a> [vault\_management\_endpoint](#input\_vault\_management\_endpoint) | KMS vault management endpoint used to create the PostgreSQL encryption key. | `string` | n/a | yes |
| <a name="input_vcn_cidr"></a> [vcn\_cidr](#input\_vcn\_cidr) | Primary CIDR block of the VCN — used to scope PostgreSQL NSG ingress rules. | `string` | n/a | yes |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | VCN OCID — used to create the PostgreSQL NSG. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_endpoint"></a> [database\_endpoint](#output\_database\_endpoint) | PostgreSQL DB system primary private endpoint IP. |
| <a name="output_database_hostname"></a> [database\_hostname](#output\_database\_hostname) | PostgreSQL DB system primary endpoint FQDN (VCN DNS name). |
| <a name="output_database_identifier"></a> [database\_identifier](#output\_database\_identifier) | PostgreSQL DB system OCID. |
| <a name="output_database_secret_id"></a> [database\_secret\_id](#output\_database\_secret\_id) | OCI Vault secret OCID that stores database credentials, host, and port. |
