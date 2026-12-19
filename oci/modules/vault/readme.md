## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |
| <a name="requirement_time"></a> [time](#requirement\_time) | >= 0.14.2 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |
| <a name="provider_time"></a> [time](#provider\_time) | >= 0.14.2 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_kms_key.workload](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_kms_vault.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_vault) | resource |
| [time_sleep.wait_for_vault](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where Vault, Keys, and policies are created | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in naming and tags | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_workload_keys"></a> [workload\_keys](#input\_workload\_keys) | Set of key display name suffixes. Each entry becomes a key named "<environment>-<name>" (e.g. ["oke-cluster-key", "oke-workers-key"]). | `set(string)` | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_key_ids"></a> [key\_ids](#output\_key\_ids) | Map of workload key name to key OCID (e.g. key\_ocids["oke-cluster-key"]). |
| <a name="output_vault_id"></a> [vault\_id](#output\_vault\_id) | OCID of the KMS vault created by this module. Routed through the propagation delay so consumers wait before using it. |
| <a name="output_vault_management_endpoint"></a> [vault\_management\_endpoint](#output\_vault\_management\_endpoint) | Management endpoint of the KMS vault created by this module. Routed through the propagation delay so consumers wait before creating keys. |
