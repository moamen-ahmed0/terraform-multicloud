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
| <a name="module_cloudflare_tunnel"></a> [cloudflare\_tunnel](#module\_cloudflare\_tunnel) | ../ | n/a |
| <a name="module_network"></a> [network](#module\_network) | ../../network | n/a |
| <a name="module_vault"></a> [vault](#module\_vault) | ../../vault | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name: dev \| staging \| prod. | `string` | n/a | yes |
| <a name="input_profile"></a> [profile](#input\_profile) | OCI CLI config profile name. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | OCI region (e.g. af-casablanca-1). | `string` | n/a | yes |
| <a name="input_vcn_cidrs"></a> [vcn\_cidrs](#input\_vcn\_cidrs) | VCN CIDR blocks for the network module. | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cloudflare_tunnel_instance_id"></a> [cloudflare\_tunnel\_instance\_id](#output\_cloudflare\_tunnel\_instance\_id) | OCID of the Cloudflare Tunnel instance. |
| <a name="output_cloudflare_tunnel_private_ip"></a> [cloudflare\_tunnel\_private\_ip](#output\_cloudflare\_tunnel\_private\_ip) | Private IP of the Cloudflare Tunnel instance. |
| <a name="output_cloudflared_ssh_command"></a> [cloudflared\_ssh\_command](#output\_cloudflared\_ssh\_command) | SSH command for the cloudflared VM — reach the private IP with WARP up |
| <a name="output_cloudflared_ssh_secret_name"></a> [cloudflared\_ssh\_secret\_name](#output\_cloudflared\_ssh\_secret\_name) | Vault secret holding the cloudflared VM SSH private key. |
