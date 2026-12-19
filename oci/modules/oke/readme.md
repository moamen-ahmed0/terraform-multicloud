## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |
| <a name="requirement_time"></a> [time](#requirement\_time) | >= 0.14.2 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | >= 4.4.2 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |
| <a name="provider_time"></a> [time](#provider\_time) | >= 0.14.2 |
| <a name="provider_tls"></a> [tls](#provider\_tls) | >= 4.4.2 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_oke"></a> [oke](#module\_oke) | oracle-terraform-modules/oke/oci | 5.5.4 |

## Resources

| Name | Type |
| ---- | ---- |
| [oci_containerengine_addon.cluster_autoscaler](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/containerengine_addon) | resource |
| [oci_functions_application.node_pool_scaler](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/functions_application) | resource |
| [oci_functions_function.node_pool_scaler](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/functions_function) | resource |
| [oci_identity_dynamic_group.oke_cluster](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_dynamic_group) | resource |
| [oci_identity_dynamic_group.oke_workers](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_dynamic_group) | resource |
| [oci_identity_policy.oke](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_identity_policy.oke_cluster_autoscaler](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_identity_policy.oke_external_secrets](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_identity_policy.oke_node_pool_scaler](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_identity_tag.role](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_tag) | resource |
| [oci_identity_tag_namespace.oke](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_tag_namespace) | resource |
| [oci_kms_key.oke_cluster](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_kms_key.oke_worker](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_resource_scheduler_schedule.node_pool_scaler](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/resource_scheduler_schedule) | resource |
| [oci_vault_secret.worker_ssh](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [time_rotating.worker_ssh](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/rotating) | resource |
| [time_sleep.wait_for_cluster](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |
| [tls_private_key.worker_ssh](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_addon_versions"></a> [addon\_versions](#input\_addon\_versions) | Pinned OKE add-on versions. Override per environment to roll a new version through staging before prod. KubeProxy defaults to kubernetes\_version and must match it. | <pre>object({<br/>    KubeProxy               = optional(string) # null = kubernetes_version<br/>    CoreDNS                 = optional(string, "v1.12.2-fips-4")<br/>    OciVcnIpNative          = optional(string, "v3.2.0")<br/>    CertManager             = optional(string, "v1.20.3")<br/>    KubernetesMetricsServer = optional(string, "v0.8.0+260417")<br/>    ClusterAutoscaler       = optional(string, "v1.34.3")<br/>  })</pre> | `{}` | no |
| <a name="input_boot_volume_size_gb"></a> [boot\_volume\_size\_gb](#input\_boot\_volume\_size\_gb) | Boot volume size in GB for instance-pool workers. | `number` | `50` | no |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | The OCID of the compartment to create the resources in | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | The environment to create the resources in | `string` | n/a | yes |
| <a name="input_kubernetes_version"></a> [kubernetes\_version](#input\_kubernetes\_version) | Kubernetes version for OKE cluster and node pools | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_node_pools_file"></a> [node\_pools\_file](#input\_node\_pools\_file) | Path to a YAML file with a top-level `node_pools:` map. Each entry is a node pool keyed by name (also used as the `scope` node label) with: desired\_size, min\_size, max\_size, instance\_type, ocpus, memory, subnet (must match a key in var.subnet\_ids), and optional boot\_volume\_size (overrides var.boot\_volume\_size\_gb for that pool). | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | The region to create the resources in | `string` | n/a | yes |
| <a name="input_scheduled_scaling"></a> [scheduled\_scaling](#input\_scheduled\_scaling) | Send the worker nodes to sleep outside working hours. A schedule invokes a function that sets the autoscaler bounds to 0:0 and the node pool size to 0, then restores both in the morning.<br/><br/>Fields:<br/>  enabled         : create the functions and schedules. Off by default.<br/>  image           : OCIR image for the scaler function, built by scripts/build-node-pool-scaler.sh. Required when enabled.<br/>  subnet          : subnet the function runs in; a key of var.subnet\_ids. Any private subnet with egress to OCIR and the OCI API works.<br/>  node\_pools      : pool names (keys of node\_pools\_file) to schedule. Unset means every pool, new ones included.<br/>  scale\_down\_cron : when to sleep. Defaults to 17:00 UTC = 20:00 Africa/Cairo.<br/>  scale\_up\_cron   : when to wake. Defaults to 05:00 UTC = 08:00 Africa/Cairo. | <pre>object({<br/>    enabled         = optional(bool, false)<br/>    image           = optional(string)<br/>    subnet          = optional(string, "devops-subnet")<br/>    node_pools      = optional(list(string))<br/>    scale_down_cron = optional(string, "0 17 * * *") # 17:00 UTC = 20:00 Africa/Cairo<br/>    scale_up_cron   = optional(string, "0 5 * * *")  # 05:00 UTC = 08:00 Africa/Cairo<br/>  })</pre> | `{}` | no |
| <a name="input_ssh_key_rotation_days"></a> [ssh\_key\_rotation\_days](#input\_ssh\_key\_rotation\_days) | Rotate the worker-node SSH keypair after this many days. Existing nodes keep the old key until cycled; node cycling rolls them onto the new key. Changing this value also rotates the key immediately. | `number` | `90` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Map of subnet name to subnet OCID from network-module outputs. | `map(string)` | n/a | yes |
| <a name="input_subnet_names"></a> [subnet\_names](#input\_subnet\_names) | Which subnet (a key of subnet\_ids) to use for each OKE role. | <pre>object({<br/>    cp          = optional(string, "cp-subnet")<br/>    workers     = optional(string, "workload-subnet")<br/>    pods        = optional(string, "pods-subnet")<br/>    public_lb   = optional(string, "public-lb-subnet")<br/>    internal_lb = optional(string, "internal-lb-subnet")<br/>  })</pre> | `{}` | no |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_vault_id"></a> [vault\_id](#input\_vault\_id) | OCID of the KMS vault where the worker-node SSH private key secret is stored. | `string` | n/a | yes |
| <a name="input_vault_management_endpoint"></a> [vault\_management\_endpoint](#input\_vault\_management\_endpoint) | KMS vault management endpoint used to create OKE encryption keys. | `string` | n/a | yes |
| <a name="input_vcn_cidrs"></a> [vcn\_cidrs](#input\_vcn\_cidrs) | VCN CIDR blocks. Used for control\_plane\_allowed\_cidrs (private endpoint access). | `list(string)` | n/a | yes |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | Existing VCN OCID where OKE cluster will be created. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cluster_endpoints"></a> [cluster\_endpoints](#output\_cluster\_endpoints) | Kubernetes API public/private endpoints. |
| <a name="output_cluster_id"></a> [cluster\_id](#output\_cluster\_id) | OKE cluster OCID (for oci ce node-pool list, autoscaler, OCI Native Ingress Controller values.yaml cluster\_id, etc.). |
| <a name="output_compartment_id"></a> [compartment\_id](#output\_compartment\_id) | Same as compartment\_id; use for OCI Native Ingress Controller Helm values (compartment\_id). |
| <a name="output_node_pool_scaler"></a> [node\_pool\_scaler](#output\_node\_pool\_scaler) | Scheduled worker scaling: the deployed scaler image tag, function and schedule OCIDs for manual invokes and schedule status. Empty when scheduled\_scaling.enabled is false. |
| <a name="output_nsg_ids"></a> [nsg\_ids](#output\_nsg\_ids) | Map of the OKE-managed NSG OCIDs (cp, workers, pods, pub\_lb, int\_lb). Use as NSG-to-NSG rule sources in other stacks, e.g. allow only workers/pods to reach a database NSG. |
| <a name="output_region"></a> [region](#output\_region) | OCI region identifier (e.g. af-casablanca-1); use for NIC values.yaml region. |
| <a name="output_worker_pool_ids"></a> [worker\_pool\_ids](#output\_worker\_pool\_ids) | Map of scope name to node pool OCID. Used by Cluster Autoscaler --nodes=min:max:<pool\_id> args. |
| <a name="output_worker_ssh_secret_name"></a> [worker\_ssh\_secret\_name](#output\_worker\_ssh\_secret\_name) | Name of the Vault secret holding the worker-node SSH private key. Fetch with: oci vault secret-bundle get-secret-bundle-by-name. |
