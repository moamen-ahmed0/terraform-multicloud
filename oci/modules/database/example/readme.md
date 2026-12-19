## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | 10.0.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_database"></a> [database](#module\_database) | ../ | n/a |
| <a name="module_network"></a> [network](#module\_network) | ../../network | n/a |
| <a name="module_vault"></a> [vault](#module\_vault) | ../../vault | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where resources are created. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g. poc, staging, prod). | `string` | n/a | yes |
| <a name="input_profile"></a> [profile](#input\_profile) | OCI CLI profile name to use for authentication. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | OCI region (e.g. af-casablanca-1). | `string` | n/a | yes |
| <a name="input_vcn_cidrs"></a> [vcn\_cidrs](#input\_vcn\_cidrs) | CIDR blocks for the VCN. | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_endpoints"></a> [database\_endpoints](#output\_database\_endpoints) | n/a |
| <a name="output_database_identifiers"></a> [database\_identifiers](#output\_database\_identifiers) | n/a |
