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
| <a name="module_object_storage"></a> [object\_storage](#module\_object\_storage) | ../ | n/a |
| <a name="module_vault"></a> [vault](#module\_vault) | ../../vault | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where resources are created | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource naming (e.g. staging, prod) | `string` | n/a | yes |
| <a name="input_profile"></a> [profile](#input\_profile) | Profile used for OCI provider | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | OCI region (e.g. af-casablanca-1) | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_buckets"></a> [buckets](#output\_buckets) | Map of bucket name => { bucket\_name, namespace, par\_url } |
