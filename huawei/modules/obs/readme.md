## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | >= 1.101.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | >= 1.101.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_kms_key.object_storage](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/kms_key) | resource |
| [huaweicloud_obs_bucket.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/obs_bucket) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_buckets_yaml"></a> [buckets\_yaml](#input\_buckets\_yaml) | Path to the YAML file containing bucket definitions. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | HuaweiCloud region | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bucket_domain_names"></a> [bucket\_domain\_names](#output\_bucket\_domain\_names) | Map of logical bucket name -&gt; bucket domain name |
| <a name="output_bucket_endpoint"></a> [bucket\_endpoint](#output\_bucket\_endpoint) | Map of logical bucket name -&gt; bucket domain name (OBS endpoint) |
| <a name="output_bucket_ids"></a> [bucket\_ids](#output\_bucket\_ids) | Map of logical bucket name -&gt; bucket ID |
| <a name="output_bucket_names"></a> [bucket\_names](#output\_bucket\_names) | Map of logical bucket name -&gt; actual bucket name |
| <a name="output_bucket_regions"></a> [bucket\_regions](#output\_bucket\_regions) | Map of logical bucket name -&gt; region |
