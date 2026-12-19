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
| [oci_identity_policy.object_storage](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_kms_key.object_storage](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_objectstorage_bucket.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_bucket) | resource |
| [time_sleep.iam_propagation](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |
| [oci_objectstorage_namespace.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/objectstorage_namespace) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_buckets_file"></a> [buckets\_file](#input\_buckets\_file) | Path to a YAML file listing bucket names under the `buckets` key. | `string` | n/a | yes |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where all resources are created | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource naming (e.g. staging, prod) | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | OCI region (e.g. af-casablanca-1) | `string` | n/a | yes |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_vault_management_endpoint"></a> [vault\_management\_endpoint](#input\_vault\_management\_endpoint) | KMS vault management endpoint used to create the bucket encryption key. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_buckets"></a> [buckets](#output\_buckets) | Map of input bucket name => { bucket\_name, namespace } |
