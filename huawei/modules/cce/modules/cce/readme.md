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
| [huaweicloud_cce_cluster.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/cce_cluster) | resource |
| [huaweicloud_networking_secgroup_rule.apiserver_from_internet](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/networking_secgroup_rule) | resource |
| [huaweicloud_vpc_eip.apiserver](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpc_eip) | resource |
| [huaweicloud_networking_secgroups.all](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/networking_secgroups) | data source |
| [huaweicloud_vpc_subnet.eni](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/vpc_subnet) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cluster_version"></a> [cluster\_version](#input\_cluster\_version) | Kubernetes cluster version. | `string` | `"v1.35"` | no |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | Shared tags. The pool merges in its own Name tag. | `map(string)` | `{}` | no |
| <a name="input_enable_public_endpoint"></a> [enable\_public\_endpoint](#input\_enable\_public\_endpoint) | Bind an EIP to the kube-apiserver so kubectl works from outside the VPC. | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | The environment name (e.g., dev, demo, prod). | `string` | `""` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_subnet_cidrs"></a> [subnet\_cidrs](#input\_subnet\_cidrs) | List of subnet CIDRs for the CCE cluster. | `map(string)` | `{}` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | List of subnet IDs for the CCE cluster. | `map(string)` | `{}` | no |
| <a name="input_subnet_names"></a> [subnet\_names](#input\_subnet\_names) | Which subnet (a key of subnet\_ids) to use for each CCE role. | <pre>object({<br/>    cp   = optional(string, "cp-subnet")<br/>    pods = optional(string, "pods-subnet")<br/>  })</pre> | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID where the CCE cluster will be created. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cluster_endpoint"></a> [cluster\_endpoint](#output\_cluster\_endpoint) | Kube-apiserver access endpoint of the CCE cluster. |
| <a name="output_cluster_id"></a> [cluster\_id](#output\_cluster\_id) | ID of the CCE cluster. |
| <a name="output_cluster_name"></a> [cluster\_name](#output\_cluster\_name) | Name of the CCE cluster. |
| <a name="output_cluster_public_endpoint"></a> [cluster\_public\_endpoint](#output\_cluster\_public\_endpoint) | Cluster public endpoint |
| <a name="output_kube_config_raw"></a> [kube\_config\_raw](#output\_kube\_config\_raw) | Raw kubeconfig for the CCE cluster. |
