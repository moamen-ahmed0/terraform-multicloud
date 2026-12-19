## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | >= 4.4.2 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |
| <a name="provider_tls"></a> [tls](#provider\_tls) | >= 4.4.2 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_identity_api_key.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_api_key) | resource |
| [oci_identity_auth_token.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_auth_token) | resource |
| [oci_identity_customer_secret_key.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_customer_secret_key) | resource |
| [oci_identity_dynamic_group.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_dynamic_group) | resource |
| [oci_identity_group.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_group) | resource |
| [oci_identity_policy.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_identity_user.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_user) | resource |
| [oci_identity_user_capabilities_management.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_user_capabilities_management) | resource |
| [oci_identity_user_group_membership.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_user_group_membership) | resource |
| [oci_kms_key.credentials](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_vault_secret.api_key](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [oci_vault_secret.auth_token](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [oci_vault_secret.customer_secret_key](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [tls_private_key.api_key](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |
| [oci_objectstorage_namespace.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/objectstorage_namespace) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID the workloads live in: ${compartment\_id} in matching rules and policy statements is replaced with it, and generated credential secrets are created in it. Without tenancy\_id, IAM resources are created here too, so it must then be the tenancy OCID (users/groups always live in the tenancy root). | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource naming and tags (e.g. poc, staging, prod). | `string` | n/a | yes |
| <a name="input_iam_file"></a> [iam\_file](#input\_iam\_file) | Path to a YAML file defining IAM resources under four optional top-level keys:<br/>`groups`, `users`, `dynamic_groups`, and `policies`. In dynamic-group matching<br/>rules and policy statements, the literal token ${compartment\_id} is replaced<br/>with var.compartment\_id. Per-user credential flags (api\_key, auth\_token,<br/>customer\_secret\_key) default to false; disable\_console defaults to true<br/>(console login is off unless explicitly enabled). | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_namespace"></a> [namespace](#input\_namespace) | Object Storage namespace of the tenancy (e.g. "mynamespace"). Used to build the OCIR docker login username (<namespace>/<user-name>) stored in each auth-token secret. Optional: when unset and the auth\_token feature is used, it is looked up automatically from the tenancy via the oci\_objectstorage\_namespace data source. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | Region written into the API key configs stored in the vault. Set it when a user in iam\_file has api\_key: true. | `string` | `null` | no |
| <a name="input_tenancy_id"></a> [tenancy\_id](#input\_tenancy\_id) | Tenancy OCID. When set, groups, users, dynamic groups and policies are created in the tenancy root while compartment\_id can be a child compartment. When null, they are created in compartment\_id. | `string` | `null` | no |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_vault_id"></a> [vault\_id](#input\_vault\_id) | OCID of the KMS vault where generated user credentials are stored as secrets. Required only when a user enables a credential feature (api\_key/auth\_token/customer\_secret\_key). | `string` | `null` | no |
| <a name="input_vault_management_endpoint"></a> [vault\_management\_endpoint](#input\_vault\_management\_endpoint) | KMS vault management endpoint used to create the credential encryption key. Required only when a user enables a credential feature. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_credential_secret_names"></a> [credential\_secret\_names](#output\_credential\_secret\_names) | Map of user key -> { credential type -> Vault secret name } for generated credentials. Fetch with: oci vault secret-bundle get-secret-bundle-by-name. |
| <a name="output_dynamic_group_ids"></a> [dynamic\_group\_ids](#output\_dynamic\_group\_ids) | Map of dynamic group key -> dynamic group OCID. |
| <a name="output_dynamic_group_names"></a> [dynamic\_group\_names](#output\_dynamic\_group\_names) | Map of dynamic group key -> dynamic group name. |
| <a name="output_group_ids"></a> [group\_ids](#output\_group\_ids) | Map of group key -> group OCID. |
| <a name="output_group_names"></a> [group\_names](#output\_group\_names) | Map of group key -> group name. |
| <a name="output_policy_ids"></a> [policy\_ids](#output\_policy\_ids) | Map of policy key -> policy OCID. |
| <a name="output_policy_names"></a> [policy\_names](#output\_policy\_names) | Map of policy key -> policy name. |
| <a name="output_user_ids"></a> [user\_ids](#output\_user\_ids) | Map of user key -> user OCID. |
| <a name="output_user_names"></a> [user\_names](#output\_user\_names) | Map of user key -> user name. |
