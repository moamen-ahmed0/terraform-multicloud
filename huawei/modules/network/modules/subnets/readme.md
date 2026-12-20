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
| [huaweicloud_vpc_network_acl.private](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpc_network_acl) | resource |
| [huaweicloud_vpc_network_acl.public](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpc_network_acl) | resource |
| [huaweicloud_vpc_subnet.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpc_subnet) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | tags applied to subnets. | `map(string)` | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | environment name. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_subnets"></a> [subnets](#input\_subnets) | Map of subnets to create. Key is the subnet name. | <pre>map(object({<br/>    cidr       = string<br/>    gateway_ip = string<br/>    is_private = bool<br/>  }))</pre> | `{}` | no |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | VPC CIDR. Source for the intra-VPC ACL ingress rules. | `string` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | ID of the VPC | `string` | n/a | yes |
| <a name="input_vpn_peer_cidrs"></a> [vpn\_peer\_cidrs](#input\_vpn\_peer\_cidrs) | Networks behind the site-to-site VPN. The private ACL allows the vpn\_peer\_protocols from them. | `list(string)` | `[]` | no |
| <a name="input_vpn_peer_protocols"></a> [vpn\_peer\_protocols](#input\_vpn\_peer\_protocols) | Protocols the private ACL allows from the VPN peers (tcp, udp, icmp), all ports. Security groups still pick the ports. | `list(string)` | `["tcp"]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_network_acl_ids"></a> [network\_acl\_ids](#output\_network\_acl\_ids) | Map of tier (private/public) to network ACL ID. Null when the tier has no subnets. |
| <a name="output_subnet_cidrs"></a> [subnet\_cidrs](#output\_subnet\_cidrs) | Map of subnet name to CIDR. |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | Map of subnet name to subnet ID. |
