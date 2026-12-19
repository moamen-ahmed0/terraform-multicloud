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

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_logging_log.vcn_flow_log](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/logging_log) | resource |
| [oci_logging_log_group.flow_log_group](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/logging_log_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where flow log resources are created. | `string` | n/a | yes |
| <a name="input_defined_tags"></a> [defined\_tags](#input\_defined\_tags) | Defined tags applied to this module's resources (namespace.key => value). Empty by default. | `map(string)` | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Label prefix for resources. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | VCN OCID for which flow logs are enabled. | `string` | n/a | yes |

## Outputs

No outputs.
