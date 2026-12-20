## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | 1.17.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | 6.75.0 |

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
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name | `string` | n/a | yes |
| <a name="input_profile"></a> [profile](#input\_profile) | AWS CLI profile name | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_credential_secret_names"></a> [credential\_secret\_names](#output\_credential\_secret\_names) | Map of user -&gt; { credential type -&gt; Secrets Manager secret name } for generated credentials. |
| <a name="output_group_arns"></a> [group\_arns](#output\_group\_arns) | n/a |
| <a name="output_policy_arns"></a> [policy\_arns](#output\_policy\_arns) | n/a |
| <a name="output_role_arns"></a> [role\_arns](#output\_role\_arns) | n/a |
| <a name="output_user_arns"></a> [user\_arns](#output\_user\_arns) | n/a |
