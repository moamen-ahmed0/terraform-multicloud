## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.9.1 |
| <a name="requirement_time"></a> [time](#requirement\_time) | >= 0.14.2 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.9.1 |
| <a name="provider_time"></a> [time](#provider\_time) | >= 0.14.2 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_identity_customer_secret_key.observability](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_customer_secret_key) | resource |
| [oci_identity_group.observability](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_group) | resource |
| [oci_identity_policy.obs_kms](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_identity_policy.observability_buckets](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_identity_user.observability](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_user) | resource |
| [oci_identity_user_capabilities_management.observability](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_user_capabilities_management) | resource |
| [oci_identity_user_group_membership.observability](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_user_group_membership) | resource |
| [oci_kms_key.observability](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_objectstorage_bucket.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_bucket) | resource |
| [oci_vault_secret.grafana_admin](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [oci_vault_secret.grafana_oncall](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [oci_vault_secret.observability_s3](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [oci_vault_secret.otel_collector_app_bearer_token](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [oci_vault_secret.otel_collector_backend_bearer_token](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [random_password.grafana_admin](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.grafana_oncall_mirage_secret_key](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.grafana_oncall_mysql_root](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.grafana_oncall_mysql_user](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.grafana_oncall_rabbitmq](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.grafana_oncall_rabbitmq_erlang_cookie](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.grafana_oncall_redis](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.grafana_oncall_secret_key](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.otel_app_bearer_token](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.otel_backend_bearer_token](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [time_sleep.iam_propagation](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |
| [oci_kms_vaults.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/kms_vaults) | data source |
| [oci_objectstorage_namespace.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/objectstorage_namespace) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where all observability resources live. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment label used in resource naming and IAM rules (e.g. staging, prod). | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | OCI region (e.g. af-casablanca-1). Used in IAM policy statements and the S3-compat endpoint URL. | `string` | n/a | yes |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_user_email"></a> [user\_email](#input\_user\_email) | Email for the observability IAM service user. | `string` | `"platform@example.com"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_access_key_id"></a> [access\_key\_id](#output\_access\_key\_id) | S3-compat access key id (AWS\_ACCESS\_KEY\_ID equivalent) — non-sensitive |
| <a name="output_bucket_names"></a> [bucket\_names](#output\_bucket\_names) | Map of component -> Object Storage bucket name |
| <a name="output_grafana_admin_secret_id"></a> [grafana\_admin\_secret\_id](#output\_grafana\_admin\_secret\_id) | OCID of the Vault secret holding the Grafana admin username / password |
| <a name="output_grafana_oncall_secret_id"></a> [grafana\_oncall\_secret\_id](#output\_grafana\_oncall\_secret\_id) | OCID of the Vault secret bundling SECRET\_KEY / MIRAGE\_SECRET\_KEY / DB / queue creds for Grafana OnCall |
| <a name="output_observability_group_name"></a> [observability\_group\_name](#output\_observability\_group\_name) | Name of the IAM group authorized on the obs buckets |
| <a name="output_observability_user_name"></a> [observability\_user\_name](#output\_observability\_user\_name) | Name of the IAM service user holding the Customer Secret Key |
| <a name="output_otel_collector_app_bearer_token_secret_id"></a> [otel\_collector\_app\_bearer\_token\_secret\_id](#output\_otel\_collector\_app\_bearer\_token\_secret\_id) | OCID of the Vault secret holding the application-side OTel collector bearer token |
| <a name="output_otel_collector_backend_bearer_token_secret_id"></a> [otel\_collector\_backend\_bearer\_token\_secret\_id](#output\_otel\_collector\_backend\_bearer\_token\_secret\_id) | OCID of the Vault secret holding the backend-side OTel collector bearer token |
| <a name="output_s3_endpoint"></a> [s3\_endpoint](#output\_s3\_endpoint) | OCI Object Storage S3-compatible endpoint URL (point Thanos/Loki/Tempo S3 clients at this) |
| <a name="output_vault_secret_id"></a> [vault\_secret\_id](#output\_vault\_secret\_id) | OCID of the Vault secret containing the S3 access\_key / secret\_key / endpoint / buckets blob |
