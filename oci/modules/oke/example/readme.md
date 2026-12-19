## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | 10.0.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_network"></a> [network](#module\_network) | ../../network | n/a |
| <a name="module_oke"></a> [oke](#module\_oke) | ../ | n/a |
| <a name="module_vault"></a> [vault](#module\_vault) | ../../vault | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_addon_versions"></a> [addon\_versions](#input\_addon\_versions) | n/a | `map(string)` | `{}` | no |
| <a name="input_boot_volume_size_gb"></a> [boot\_volume\_size\_gb](#input\_boot\_volume\_size\_gb) | n/a | `number` | `50` | no |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | n/a | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | n/a | `string` | n/a | yes |
| <a name="input_kubernetes_version"></a> [kubernetes\_version](#input\_kubernetes\_version) | n/a | `string` | n/a | yes |
| <a name="input_node_pool_scaler_image"></a> [node\_pool\_scaler\_image](#input\_node\_pool\_scaler\_image) | n/a | `string` | `null` | no |
| <a name="input_profile"></a> [profile](#input\_profile) | n/a | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | n/a | `string` | n/a | yes |
| <a name="input_vcn_cidrs"></a> [vcn\_cidrs](#input\_vcn\_cidrs) | n/a | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_oke_cluster_id"></a> [oke\_cluster\_id](#output\_oke\_cluster\_id) | OKE cluster OCID |
| <a name="output_oke_node_pool_scaler"></a> [oke\_node\_pool\_scaler](#output\_oke\_node\_pool\_scaler) | Scheduled worker scaling: function and schedule OCIDs (empty unless node\_pool\_scaler\_image is set) |
| <a name="output_oke_worker_pool_ids"></a> [oke\_worker\_pool\_ids](#output\_oke\_worker\_pool\_ids) | Map of scope name to node pool OCID — use these in Cluster Autoscaler --nodes= args |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | Subnet IDs map created by network module |
| <a name="output_vcn_id"></a> [vcn\_id](#output\_vcn\_id) | VCN ID created by network module |
