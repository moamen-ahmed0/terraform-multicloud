## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | >= 4.4.2 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |
| <a name="provider_tls"></a> [tls](#provider\_tls) | >= 4.4.2 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_core_instance.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_instance) | resource |
| [oci_core_network_security_group.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group) | resource |
| [oci_core_network_security_group_security_rule.egress_all](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_core_network_security_group_security_rule.ssh_ingress](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_identity_policy.tunnel_token](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_policy) | resource |
| [oci_kms_key.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/kms_key) | resource |
| [oci_vault_secret.ssh](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [oci_vault_secret.tunnel_token](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/vault_secret) | resource |
| [terraform_data.tunnel_token](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [tls_private_key.ssh](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |
| [oci_core_images.os](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/core_images) | data source |
| [oci_identity_availability_domain.ad](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/identity_availability_domain) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where the cloudflared instance and NSG will be created. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g. dev, staging, prod). Used in resource display names and tags. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_ssh_cidrs"></a> [ssh\_cidrs](#input\_ssh\_cidrs) | CIDR blocks allowed to SSH into the instance (e.g. home IP, VCN CIDR). Empty list disables the SSH ingress rule. | `list(string)` | `[]` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | OCID of the subnet to attach the instance VNIC to. Must reach Cloudflare's edge on TCP/UDP 7844 outbound. | `string` | n/a | yes |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace created by the tagging module. Used when use\_defined\_tags is true. | `string` | `"governance"` | no |
| <a name="input_use_defined_tags"></a> [use\_defined\_tags](#input\_use\_defined\_tags) | When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way. | `bool` | `false` | no |
| <a name="input_vault_id"></a> [vault\_id](#input\_vault\_id) | OCID of the KMS vault where the SSH private key secret is stored. | `string` | n/a | yes |
| <a name="input_vault_management_endpoint"></a> [vault\_management\_endpoint](#input\_vault\_management\_endpoint) | KMS vault management endpoint used to create the SSH key encryption key. | `string` | n/a | yes |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | OCID of the VCN where the NSG will be created. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | OCID of the Cloudflare Tunnel instance. |
| <a name="output_nsg_id"></a> [nsg\_id](#output\_nsg\_id) | OCID of the NSG attached to the Cloudflare Tunnel VNIC. |
| <a name="output_private_ip"></a> [private\_ip](#output\_private\_ip) | Private IP of the Cloudflare Tunnel instance VNIC. |
| <a name="output_ssh_secret_name"></a> [ssh\_secret\_name](#output\_ssh\_secret\_name) | Name of the Vault secret holding the instance SSH private key. Fetch with: oci vault secret-bundle get-secret-bundle-by-name. |
| <a name="output_tunnel_token_version"></a> [tunnel\_token\_version](#output\_tunnel\_token\_version) | Current version of the tunnel token secret; changes when the token is updated in the Vault. |
