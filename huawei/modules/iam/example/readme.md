## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | 1.101.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_iam"></a> [iam](#module\_iam) | ../ | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource naming and tags. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Huawei Cloud region, e. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_agency_ids"></a> [agency\_ids](#output\_agency\_ids) | Created agency IDs |
| <a name="output_credential_secret_names"></a> [credential\_secret\_names](#output\_credential\_secret\_names) | Generated credential secret names |
| <a name="output_group_ids"></a> [group\_ids](#output\_group\_ids) | Created IAM group IDs |
| <a name="output_policy_ids"></a> [policy\_ids](#output\_policy\_ids) | Created custom policy IDs |
| <a name="output_user_ids"></a> [user\_ids](#output\_user\_ids) | Created IAM user IDs |
