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
| [huaweicloud_cce_node_pool.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/cce_node_pool) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cluster_id"></a> [cluster\_id](#input\_cluster\_id) | ID of the CCE cluster the pools belong to. | `string` | n/a | yes |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | Shared tags applied to every node pool. Each pool merges in its own Name tag. | `map(string)` | `{}` | no |
| <a name="input_evs_kms_agency_id"></a> [evs\_kms\_agency\_id](#input\_evs\_kms\_agency\_id) | ID of the IAM-managed EVSAccessKMS agency required before creating KMS-encrypted EVS volumes. | `string` | n/a | yes |
| <a name="input_key_pair"></a> [key\_pair](#input\_key\_pair) | SSH key pair name shared by all node pools in the cluster. | `string` | n/a | yes |
| <a name="input_kms_key_id"></a> [kms\_key\_id](#input\_kms\_key\_id) | KMS key ID used to encrypt node-pool volumes. | `string` | n/a | yes |
| <a name="input_node_image_id"></a> [node\_image\_id](#input\_node\_image\_id) | Custom node image (private image from a CCE base image of the same OS) for every pool. null keeps CCE's stock image. | `string` | `null` | no |
| <a name="input_node_pools"></a> [node\_pools](#input\_node\_pools) | Map of node pool configurations keyed by pool name. | <pre>map(object({<br/>    name             = string<br/>    desired_size     = number<br/>    min_size         = number<br/>    max_size         = number<br/>    instance_type    = string<br/>    subnet_id        = string<br/>    boot_volume_size = number<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_node_pool_ids"></a> [node\_pool\_ids](#output\_node\_pool\_ids) | Map of node pool name → node pool ID. |
