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
| [huaweicloud_vpn_connection.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpn_connection) | resource |
| [huaweicloud_vpn_customer_gateway.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpn_customer_gateway) | resource |
| [huaweicloud_vpn_gateway.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/vpn_gateway) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_availability_zones"></a> [availability\_zones](#input\_availability\_zones) | Availability zones of the VPN gateway. The default is for af-north-1. | `list(string)` | `["af-north-1a"]` | no |
| <a name="input_bandwidth_size"></a> [bandwidth\_size](#input\_bandwidth\_size) | Bandwidth in Mbit/s of each gateway EIP, used when the gateway is created (billed by traffic). It caps the whole VPN. Later changes are ignored: change it in place on the EIP bandwidth. | `number` | `10` | no |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | Tags applied to this module's resources. | `map(string)` | `{}` | no |
| <a name="input_connect_subnet_id"></a> [connect\_subnet\_id](#input\_connect\_subnet\_id) | Subnet the VPN gateway uses for its own interface. Can be null while there are no connections. | `string` | `null` | no |
| <a name="input_connections"></a> [connections](#input\_connections) | Site-to-site IPsec connections keyed by peer name. Defaults live in the type; see readme.md for the full field list. | <pre>map(object({<br/>    # ---- From the integration ----<br/>    peer_gateway_ip        = string                 # their public VPN endpoint<br/>    backup_peer_gateway_ip = optional(string, null) # their standby endpoint; fans out into a second connection on our standby EIP<br/><br/>    # ---- Existing customer gateways ----<br/>    # Huawei allows one customer gateway per peer IP in an account. If one<br/>    # already exists for the IP (e.g. another VPN to the same firewall), give<br/>    # its ID: it is used as is, never created or deleted here.<br/>    customer_gateway_id        = optional(string, null) # for peer_gateway_ip; null = create one<br/>    backup_customer_gateway_id = optional(string, null) # for backup_peer_gateway_ip; null = create one<br/><br/>    # ---- Optional ----<br/>    peer_subnets    = optional(list(string), []) # their CIDRs; required under static, optional under policy (policy_rules covers it instead)<br/>    vpn_type        = optional(string, "static") # static \| policy<br/>    peer_id_type    = optional(string, "ip")     # ip \| fqdn<br/>    use_standby_eip = optional(bool, false)      # dial from our standby EIP instead of the master<br/>    ha_role         = optional(string, null)     # master \| slave<br/>    enable_nqa      = optional(bool, null)       # link-quality probing<br/><br/>    # ---- Static routing ----<br/>    tunnel_local_address = optional(string, null) # our tunnel interface address<br/>    tunnel_peer_address  = optional(string, null) # their tunnel interface address<br/><br/>    # ---- Policy routing: selectors, required when vpn_type = "policy" ----<br/>    # Omit entirely to get one rule for free: local_subnets[0] <-> peer_subnets.<br/>    policy_rules = optional(list(object({<br/>      rule_index  = optional(number, null) # defaults to position in the list, starting at 1<br/>      source      = string                 # ours<br/>      destination = list(string)           # theirs<br/>    })), [])<br/><br/>    # ---- Crypto: must match the integration's phase 1 / phase 2 sheet ----<br/>    # Omit either to keep Huawei's default proposal.<br/>    ikepolicy = optional(object({<br/>      ike_version              = optional(string, "v2")<br/>      authentication_algorithm = optional(string, "sha2-256")<br/>      encryption_algorithm     = optional(string, "aes-256")<br/>      dh_group                 = optional(string, "group14")<br/>      lifetime_seconds         = optional(number, 28800)<br/>      authentication_method    = optional(string, "pre-share") # pre-share \| digital-envelope-v2<br/>      local_id_type            = optional(string, null)<br/>      local_id                 = optional(string, null)<br/>      peer_id_type             = optional(string, null)<br/>      peer_id                  = optional(string, null)<br/>      phase1_negotiation_mode  = optional(string, null) # v1 only<br/>    }), null)<br/><br/>    ipsecpolicy = optional(object({<br/>      authentication_algorithm = optional(string, "sha2-256")<br/>      encryption_algorithm     = optional(string, "aes-256")<br/>      pfs                      = optional(string, "group14")<br/>      lifetime_seconds         = optional(number, 3600)<br/>      encapsulation_mode       = optional(string, "tunnel")<br/>      transform_protocol       = optional(string, "esp")<br/>    }), null)<br/>  }))</pre> | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Label prefix for resources. | `string` | n/a | yes |
| <a name="input_local_subnets"></a> [local\_subnets](#input\_local\_subnets) | Our CIDRs advertised to the peers. Must not overlap the peer subnets. | `list(string)` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Unique name for this VPN gateway within the environment. It is included in all resource names. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_shared_secrets"></a> [shared\_secrets](#input\_shared\_secrets) | PSK per connection, keyed like connections (e.g. { aws-prod = "..." }). A "&lt;key&gt;-backup" fan-out (see backup\_peer\_gateway\_ip) shares &lt;key&gt;'s PSK unless you also set its own. AWS peers: 8-64 chars, alphanumeric plus . and \_, no leading zero. | `map(string)` | `{}` | no |
| <a name="input_tunnel_prefix_length"></a> [tunnel\_prefix\_length](#input\_tunnel\_prefix\_length) | Prefix length added to tunnel addresses given without one. | `number` | `30` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID to attach the VPN gateway to. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_connection_ids"></a> [connection\_ids](#output\_connection\_ids) | Map of connection name to VPN connection ID. |
| <a name="output_connections"></a> [connections](#output\_connections) | Per-connection detail to hand to the peer: the addresses each side dials,<br/>the routing mode and the live status. Pre-shared keys are NOT here — send<br/>those over a secure channel.<br/><br/>ACTIVE means IKE negotiated, not that traffic flows. Routes and security<br/>groups are checked separately. |
| <a name="output_customer_gateway_ids"></a> [customer\_gateway\_ids](#output\_customer\_gateway\_ids) | Map of connection name to customer gateway ID. |
| <a name="output_gateway_id"></a> [gateway\_id](#output\_gateway\_id) | ID of the VPN gateway, or null when no connections are defined. |
| <a name="output_gateway_master_eip"></a> [gateway\_master\_eip](#output\_gateway\_master\_eip) | Our public endpoint. This is the address the peer dials. |
| <a name="output_gateway_standby_eip"></a> [gateway\_standby\_eip](#output\_gateway\_standby\_eip) | Standby endpoint. Billed, but idle unless a connection uses it. |
| <a name="output_gateway_status"></a> [gateway\_status](#output\_gateway\_status) | Status of the VPN gateway. |
