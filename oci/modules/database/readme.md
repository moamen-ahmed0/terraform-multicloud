## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_mysql"></a> [mysql](#module\_mysql) | ./mysql | n/a |
| <a name="module_postgresql"></a> [postgresql](#module\_postgresql) | ./postgresql | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [oci_identity_availability_domains.ads](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/identity_availability_domains) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where DB systems are created. | `string` | n/a | yes |
| <a name="input_database_config_file"></a> [database\_config\_file](#input\_database\_config\_file) | Path to a YAML file with top-level 'mysql:' and/or 'postgresql:' keys. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g., staging, prod, dev). | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | OCI region — used in MySQL IAM policy statements for object storage. | `string` | n/a | yes |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Map of subnet IDs keyed by subnet name. | `map(string)` | n/a | yes |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace. When false, no governance tags are applied. Passed through to the mysql and postgresql submodules. | `bool` | `false` | no |
| <a name="input_vault_id"></a> [vault\_id](#input\_vault\_id) | OCI Vault OCID used to store database credentials. | `string` | n/a | yes |
| <a name="input_vault_management_endpoint"></a> [vault\_management\_endpoint](#input\_vault\_management\_endpoint) | KMS vault management endpoint used to create per-database encryption keys. | `string` | n/a | yes |
| <a name="input_vcn_cidr"></a> [vcn\_cidr](#input\_vcn\_cidr) | Primary CIDR block of the VCN — used to scope DB NSG ingress rules. | `string` | n/a | yes |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | VCN OCID — passed to submodules to create per-database NSGs. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_endpoints"></a> [database\_endpoints](#output\_database\_endpoints) | Map of DB system private IPs keyed by database name (mysql + postgresql). |
| <a name="output_database_hostnames"></a> [database\_hostnames](#output\_database\_hostnames) | Map of DB system internal FQDNs keyed by database name. MySQL returns its VCN DNS name; PostgreSQL falls back to its private IP (no DNS name on OCI). |
| <a name="output_database_identifiers"></a> [database\_identifiers](#output\_database\_identifiers) | Map of DB system OCIDs keyed by database name (mysql + postgresql). |
| <a name="output_database_secret_ids"></a> [database\_secret\_ids](#output\_database\_secret\_ids) | Map of OCI Vault secret OCIDs (with credentials, host, port) keyed by database name (mysql + postgresql). |
| <a name="output_read_replica_endpoints"></a> [read\_replica\_endpoints](#output\_read\_replica\_endpoints) | Map of MySQL read replica private IPs keyed by database name; only databases with a read replica appear. Connect with the same credentials as the source DB system. |
| <a name="output_read_replica_identifiers"></a> [read\_replica\_identifiers](#output\_read\_replica\_identifiers) | Map of MySQL read replica OCIDs keyed by database name; only databases with a read replica appear. |
