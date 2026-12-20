## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | >= 1.101.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | >= 1.101.0 |
| <a name="provider_tls"></a> [tls](#provider\_tls) | n/a |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_addons"></a> [addons](#module\_addons) | ./modules/addons | n/a |
| <a name="module_cce"></a> [cce](#module\_cce) | ./modules/cce | n/a |
| <a name="module_node_pool"></a> [node\_pool](#module\_node\_pool) | ./modules/node_pool | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_cce_cluster_pod_identity_association.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/cce_cluster_pod_identity_association) | resource |
| [huaweicloud_compute_keypair.cce](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/compute_keypair) | resource |
| [huaweicloud_csms_secret.cce_keypair](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/csms_secret) | resource |
| [huaweicloud_csms_secret.node_pool_disks_kms_key_id](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/csms_secret) | resource |
| [huaweicloud_identity_agency.pod_identity](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identity_agency) | resource |
| [huaweicloud_kms_key.node_pool_disks](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/kms_key) | resource |
| [tls_private_key.cce](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cce_yaml_path"></a> [cce\_yaml\_path](#input\_cce\_yaml\_path) | Path to the YAML configuration file containing CCE cluster and node pool specifications. | `string` | `""` | no |
| <a name="input_enable_public_endpoint"></a> [enable\_public\_endpoint](#input\_enable\_public\_endpoint) | Bind an EIP to the kube-apiserver so kubectl works from outside the VPC. Set false for a private-only API server. | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | The environment name (e.g., dev, demo, prod). | `string` | `""` | no |
| <a name="input_evs_kms_agency_id"></a> [evs\_kms\_agency\_id](#input\_evs\_kms\_agency\_id) | ID of the EVSAccessKMS agency created by the IAM module. Pass module.iam.agency\_ids["evs-kms"] to ensure the agency exists before encrypted node pools are created. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_node_image_id"></a> [node\_image\_id](#input\_node\_image\_id) | Custom node image for every node pool: a private image built from a CCE base image of the same OS (Huawei Cloud EulerOS 2.0). null keeps CCE's stock image. Applies to nodes created after the change. | `string` | `null` | no |
| <a name="input_pod_identities"></a> [pod\_identities](#input\_pod\_identities) | Pod Identity: give ONE service account temporary Huawei Cloud keys, with no access key stored anywhere.<br/>For each entry the module makes an agency with `roles` and links it to the service account.<br/>Only pods running as that service account get these rights: not other pods, not the node.<br/>The pods also need the label pod-identity.cce.io/injection: "on" (on the pod or its namespace). | <pre>map(object({<br/>    namespace       = string<br/>    service_account = string<br/>    roles           = list(string) # Huawei IAM role names, for example ["OBS ReadOnlyAccess"]<br/>  }))</pre> | `{}` | no |
| <a name="input_region"></a> [region](#input\_region) | Huawei Cloud region used for CCE resources and EVS KMS authorization. | `string` | n/a | yes |
| <a name="input_subnet_cidrs"></a> [subnet\_cidrs](#input\_subnet\_cidrs) | List of subnet CIDRs for the CCE cluster. | `map(string)` | `{}` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Map of subnet name → subnet ID, as produced by the Network module (module.Network.subnet\_ids). Each RDS instance references a subnet by name via its YAML 'subnet\_name' key. | `map(string)` | `null` | no |
| <a name="input_subnet_names"></a> [subnet\_names](#input\_subnet\_names) | Which subnet (a key of subnet\_ids) to use for each CCE role. | <pre>object({<br/>    cp   = optional(string, "cp-subnet")<br/>    pods = optional(string, "pods-subnet")<br/>  })</pre> | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The VPC ID where the CCE cluster will be created. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cluster_endpoint"></a> [cluster\_endpoint](#output\_cluster\_endpoint) | The kube-apiserver endpoint of the CCE cluster. |
| <a name="output_cluster_id"></a> [cluster\_id](#output\_cluster\_id) | The ID of the created CCE cluster. |
| <a name="output_cluster_name"></a> [cluster\_name](#output\_cluster\_name) | The name of the created CCE cluster. |
| <a name="output_keypair_name"></a> [keypair\_name](#output\_keypair\_name) | Name of the SSH key pair shared by all node pools. |
| <a name="output_kube_config_raw"></a> [kube\_config\_raw](#output\_kube\_config\_raw) | kubeconfig for the cluster. Contains admin credentials - write it to a file rather than printing it. |
| <a name="output_metrics_server_addon_id"></a> [metrics\_server\_addon\_id](#output\_metrics\_server\_addon\_id) | ID of the Kubernetes Metrics Server addon. |
| <a name="output_node_pool_ids"></a> [node\_pool\_ids](#output\_node\_pool\_ids) | Map of node pool name → node pool ID. |
| <a name="output_pod_identity_agency_names"></a> [pod\_identity\_agency\_names](#output\_pod\_identity\_agency\_names) | Map of pod identity name → the agency the module made for it. |
| <a name="output_pod_identity_association_ids"></a> [pod\_identity\_association\_ids](#output\_pod\_identity\_association\_ids) | Map of pod identity name → pod identity association ID. |
