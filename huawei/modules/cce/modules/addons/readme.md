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
| [huaweicloud_cce_addon.autoscaler](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/cce_addon) | resource |
| [huaweicloud_cce_addon.dew_provider](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/cce_addon) | resource |
| [huaweicloud_cce_addon.metrics_server](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/cce_addon) | resource |
| [huaweicloud_cce_addon_template.autoscaler](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/cce_addon_template) | data source |
| [huaweicloud_cce_addon_template.dew_provider](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/cce_addon_template) | data source |
| [huaweicloud_cce_addon_template.metrics_server](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/cce_addon_template) | data source |
| [huaweicloud_identity_projects.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/identity_projects) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cluster_id"></a> [cluster\_id](#input\_cluster\_id) | Cluster the addons are installed into. | `string` | n/a | yes |
| <a name="input_dew_provider_version"></a> [dew\_provider\_version](#input\_dew\_provider\_version) | CCE Secrets Manager for DEW add-on version. | `string` | `"1.1.123"` | no |
| <a name="input_metrics_server_version"></a> [metrics\_server\_version](#input\_metrics\_server\_version) | Kubernetes Metrics Server add-on version compatible with the CCE cluster version. | `string` | `"1.3.138"` | no |
| <a name="input_region"></a> [region](#input\_region) | Huawei region. Used to look up the IAM project ID for the autoscaler's tenant\_id. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_autoscaler_id"></a> [autoscaler\_id](#output\_autoscaler\_id) | ID of the autoscaler addon. |
| <a name="output_dew_provider_id"></a> [dew\_provider\_id](#output\_dew\_provider\_id) | ID of the CCE Secrets Manager for DEW addon. |
| <a name="output_metrics_server_id"></a> [metrics\_server\_id](#output\_metrics\_server\_id) | ID of the Kubernetes Metrics Server addon. |
