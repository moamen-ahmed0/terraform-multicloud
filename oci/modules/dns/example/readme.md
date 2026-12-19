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
| <a name="module_dns"></a> [dns](#module\_dns) | ../ | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where DNS zones are created | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name | `string` | n/a | yes |
| <a name="input_profile"></a> [profile](#input\_profile) | OCI CLI profile name | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | OCI region | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_zone_ids"></a> [zone\_ids](#output\_zone\_ids) | Map of zone name → OCID |
| <a name="output_zone_nameservers"></a> [zone\_nameservers](#output\_zone\_nameservers) | Map of zone name → NS hostnames to set at the registrar |
