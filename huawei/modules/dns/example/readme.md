## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | 1.101.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_dns"></a> [dns](#module\_dns) | ../ | n/a |
| <a name="module_network"></a> [network](#module\_network) | ../../network | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource names and tags. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Huawei Cloud region. | `string` | n/a | yes |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR block of the VPC. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_dns_inbound_endpoint_ips"></a> [dns\_inbound\_endpoint\_ips](#output\_dns\_inbound\_endpoint\_ips) | Private DNS resolver addresses for Cloudflare conditional forwarding. |
| <a name="output_zone_ids"></a> [zone\_ids](#output\_zone\_ids) | Map of zone and scope to zone ID. |
