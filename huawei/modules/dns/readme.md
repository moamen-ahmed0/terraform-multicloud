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
| [huaweicloud_dns_endpoint_assignment.inbound](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/dns_endpoint_assignment) | resource |
| [huaweicloud_dns_recordset.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/dns_recordset) | resource |
| [huaweicloud_dns_zone.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/dns_zone) | resource |
| [huaweicloud_dns_nameservers.public](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/dns_nameservers) | data source |
| [huaweicloud_vpc_subnets.dns_endpoints](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/vpc_subnets) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_endpoints_subnet_name"></a> [endpoints\_subnet\_name](#input\_endpoints\_subnet\_name) | Name of the subnet the inbound DNS endpoint is deployed to (needed for private zones). | `string` | `"dns-endpoints-subnet"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource names and tags. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | Huawei Cloud region for DNS and VPC resources. | `string` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | Huawei VPC ID to associate with every PRIVATE DNS zone. Required if zones\_file declares a PRIVATE zone. | `string` | `null` | no |
| <a name="input_zones_file"></a> [zones\_file](#input\_zones\_file) | Path to a YAML file containing a top-level zones list. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_dns_inbound_endpoint_id"></a> [dns\_inbound\_endpoint\_id](#output\_dns\_inbound\_endpoint\_id) | DNS Resolver inbound endpoint ID, or null when no endpoint is requested. |
| <a name="output_dns_inbound_endpoint_ips"></a> [dns\_inbound\_endpoint\_ips](#output\_dns\_inbound\_endpoint\_ips) | Static private IP addresses of the DNS Resolver inbound endpoint, for Cloudflare Zero Trust conditional forwarding. |
| <a name="output_nameservers"></a> [nameservers](#output\_nameservers) | Huawei Cloud public DNS nameservers; configure them with the registrar for GLOBAL zones. |
| <a name="output_private_zone_ids"></a> [private\_zone\_ids](#output\_private\_zone\_ids) | Map of PRIVATE zone keys to DNS zone IDs. |
| <a name="output_recordset_ids"></a> [recordset\_ids](#output\_recordset\_ids) | Map of &lt;zone&gt;::&lt;scope&gt;::&lt;name&gt;::&lt;type&gt; to DNS record-set ID. |
| <a name="output_zone_ids"></a> [zone\_ids](#output\_zone\_ids) | Map of &lt;zone&gt;::&lt;scope&gt; to Huawei Cloud DNS zone ID. |
