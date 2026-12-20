## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | >= 1.101.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.9.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | >= 1.101.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.9.1 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_csms_secret.access_key](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/csms_secret) | resource |
| [huaweicloud_csms_secret.console_password](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/csms_secret) | resource |
| [huaweicloud_identity_agency.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identity_agency) | resource |
| [huaweicloud_identityv5_access_key.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identityv5_access_key) | resource |
| [huaweicloud_identityv5_group.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identityv5_group) | resource |
| [huaweicloud_identityv5_group_membership.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identityv5_group_membership) | resource |
| [huaweicloud_identityv5_login_profile.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identityv5_login_profile) | resource |
| [huaweicloud_identityv5_policy.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identityv5_policy) | resource |
| [huaweicloud_identityv5_policy_group_attach.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identityv5_policy_group_attach) | resource |
| [huaweicloud_identityv5_user.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identityv5_user) | resource |
| [huaweicloud_kms_key.credentials](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/kms_key) | resource |
| [random_id.credentials_key_alias](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [random_password.console](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [huaweicloud_account.current](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/account) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | Huawei Cloud account/domain ID used for policy template substitution. Defaults to the caller account. | `string` | `null` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource naming and tags. | `string` | n/a | yes |
| <a name="input_iam_file"></a> [iam\_file](#input\_iam\_file) | Path to the YAML file defining groups, users, policies, and agencies. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_policy_dir"></a> [policy\_dir](#input\_policy\_dir) | Directory holding JSON policy documents referenced from YAML. Defaults to the YAML directory. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | Huawei Cloud region. IAM is global, but KMS and CSMS credential secrets are regional. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_agency_ids"></a> [agency\_ids](#output\_agency\_ids) | Map of logical agency name -&gt; agency ID |
| <a name="output_agency_names"></a> [agency\_names](#output\_agency\_names) | Map of logical agency name -&gt; agency name |
| <a name="output_credential_secret_names"></a> [credential\_secret\_names](#output\_credential\_secret\_names) | Map of user key -&gt; generated CSMS secret names |
| <a name="output_group_ids"></a> [group\_ids](#output\_group\_ids) | Map of logical group name -&gt; group ID |
| <a name="output_group_names"></a> [group\_names](#output\_group\_names) | Map of logical group name -&gt; group name |
| <a name="output_policy_ids"></a> [policy\_ids](#output\_policy\_ids) | Map of logical policy name -&gt; custom policy ID |
| <a name="output_policy_names"></a> [policy\_names](#output\_policy\_names) | Map of logical policy name -&gt; custom policy name |
| <a name="output_user_ids"></a> [user\_ids](#output\_user\_ids) | Map of logical user name -&gt; user ID |
| <a name="output_user_names"></a> [user\_names](#output\_user\_names) | Map of logical user name -&gt; user name |
