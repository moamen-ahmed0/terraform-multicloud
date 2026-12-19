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
| <a name="module_iam"></a> [iam](#module\_iam) | ../ | n/a |
| <a name="module_vault"></a> [vault](#module\_vault) | ../../vault | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | OCI compartment ID | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name | `string` | n/a | yes |
| <a name="input_profile"></a> [profile](#input\_profile) | OCI CLI profile name | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | OCI region | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_credential_secret_names"></a> [credential\_secret\_names](#output\_credential\_secret\_names) | Map of user -> { credential type -> Vault secret name } for generated credentials. |
| <a name="output_dynamic_group_ids"></a> [dynamic\_group\_ids](#output\_dynamic\_group\_ids) | n/a |
| <a name="output_group_ids"></a> [group\_ids](#output\_group\_ids) | n/a |
| <a name="output_policy_ids"></a> [policy\_ids](#output\_policy\_ids) | n/a |
| <a name="output_user_ids"></a> [user\_ids](#output\_user\_ids) | n/a |
