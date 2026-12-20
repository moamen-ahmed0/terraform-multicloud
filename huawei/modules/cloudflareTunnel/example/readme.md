## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | 1.101.0 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | ~> 4.4 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | 1.101.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_cloudflare_tunnel"></a> [cloudflare\_tunnel](#module\_cloudflare\_tunnel) | ../ | n/a |
| <a name="module_network"></a> [network](#module\_network) | ../../network | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_identity_agency.evs_access_kms](https://registry.terraform.io/providers/huaweicloud/huaweicloud/1.101.0/docs/resources/identity_agency) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment prefix. | `string` | `"dev"` | no |
| <a name="input_region"></a> [region](#input\_region) | Huawei Cloud region. | `string` | `"af-north-1"` | no |
| <a name="input_ssh_cidrs"></a> [ssh\_cidrs](#input\_ssh\_cidrs) | CIDRs allowed to SSH to the private connector. | `list(string)` | `[]` | no |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR used by the example Network module. | `string` | `"192.168.0.0/16"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cloudflare_connector"></a> [cloudflare\_connector](#output\_cloudflare\_connector) | Created Cloudflare Tunnel connector details. |
