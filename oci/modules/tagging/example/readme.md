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
| <a name="module_tagging"></a> [tagging](#module\_tagging) | ../ | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where the tag namespace is created (typically the tenancy) | `string` | n/a | yes |
| <a name="input_profile"></a> [profile](#input\_profile) | Profile used for OCI provider | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | OCI region (e.g. af-casablanca-1) | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_namespace"></a> [namespace](#output\_namespace) | Governance tag namespace name — pass to other modules as tag\_namespace. |
| <a name="output_tag_ids"></a> [tag\_ids](#output\_tag\_ids) | Map of tag key name => tag definition OCID. |
