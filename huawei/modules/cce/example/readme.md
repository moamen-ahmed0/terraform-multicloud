## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | 1.101.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | 1.101.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_cce_cluster"></a> [cce\_cluster](#module\_cce\_cluster) | ../ | n/a |
| <a name="module_cloudflare_tunnel"></a> [cloudflare\_tunnel](#module\_cloudflare\_tunnel) | ../../cloudflareTunnel | n/a |
| <a name="module_database"></a> [database](#module\_database) | ../../database | n/a |
| <a name="module_dns"></a> [dns](#module\_dns) | ../../dns | n/a |
| <a name="module_network"></a> [network](#module\_network) | ../../network | n/a |
| <a name="module_obs"></a> [obs](#module\_obs) | ../../obs | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_identity_agency.evs_access_kms](https://registry.terraform.io/providers/huaweicloud/huaweicloud/1.101.0/docs/resources/identity_agency) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Short environment label used as a naming prefix. | `string` | `"dev"` | no |
| <a name="input_region"></a> [region](#input\_region) | HuaweiCloud region to deploy resources into. | `string` | `"af-north-1"` | no |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR block assigned to the VPC. | `string` | `"192.168.0.0/16"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bucket_domain_names"></a> [bucket\_domain\_names](#output\_bucket\_domain\_names) | Map of logical bucket name -&gt; bucket domain name |
| <a name="output_bucket_endpoint"></a> [bucket\_endpoint](#output\_bucket\_endpoint) | Map of logical bucket name -&gt; bucket endpoint |
| <a name="output_bucket_ids"></a> [bucket\_ids](#output\_bucket\_ids) | Map of logical bucket name -&gt; bucket ID |
| <a name="output_bucket_names"></a> [bucket\_names](#output\_bucket\_names) | Map of logical bucket name -&gt; actual bucket name |
| <a name="output_bucket_regions"></a> [bucket\_regions](#output\_bucket\_regions) | Map of logical bucket name -&gt; region |
| <a name="output_cluster_endpoint"></a> [cluster\_endpoint](#output\_cluster\_endpoint) | The endpoint of the CCE cluster. |
| <a name="output_cluster_id"></a> [cluster\_id](#output\_cluster\_id) | The ID of the created CCE cluster. |
| <a name="output_cluster_name"></a> [cluster\_name](#output\_cluster\_name) | The name of the created CCE cluster. |
| <a name="output_connect"></a> [connect](#output\_connect) | connect |
| <a name="output_database_instances"></a> [database\_instances](#output\_database\_instances) | Details of created RDS database instances (id, name, private\_ip, status, port). |
| <a name="output_database_private_ips"></a> [database\_private\_ips](#output\_database\_private\_ips) | Map of instance key -&gt; private IP address of each RDS instance. |
| <a name="output_kube_config_raw"></a> [kube\_config\_raw](#output\_kube\_config\_raw) | kubeconfig for the cluster. Contains admin credentials. |
| <a name="output_node_pool_ids"></a> [node\_pool\_ids](#output\_node\_pool\_ids) | Map of created CCE node pool IDs. |
