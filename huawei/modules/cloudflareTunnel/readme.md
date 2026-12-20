## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_huaweicloud"></a> [huaweicloud](#requirement\_huaweicloud) | >= 1.101.0 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | >= 4.4.2 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_huaweicloud"></a> [huaweicloud](#provider\_huaweicloud) | >= 1.101.0 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |
| <a name="provider_tls"></a> [tls](#provider\_tls) | >= 4.4.2 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [huaweicloud_compute_instance.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/compute_instance) | resource |
| [huaweicloud_compute_keypair.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/compute_keypair) | resource |
| [huaweicloud_csms_secret.cloudflare_tunnel_token](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/csms_secret) | resource |
| [huaweicloud_csms_secret.ssh_private_key](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/csms_secret) | resource |
| [huaweicloud_identity_agency.cloudflare_token_reader](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/identity_agency) | resource |
| [huaweicloud_kms_key.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/kms_key) | resource |
| [huaweicloud_networking_secgroup.this](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/networking_secgroup) | resource |
| [huaweicloud_networking_secgroup_rule.egress](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/networking_secgroup_rule) | resource |
| [huaweicloud_networking_secgroup_rule.ssh](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/resources/networking_secgroup_rule) | resource |
| [terraform_data.cloud_init](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [tls_private_key.ssh](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |
| [huaweicloud_vpc_subnet.selected](https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs/data-sources/vpc_subnet) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_availability_zone"></a> [availability\_zone](#input\_availability\_zone) | Availability zone of the tunnel VM. The default is for af-north-1. | `string` | `"af-north-1a"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment prefix used in resource names. | `string` | n/a | yes |
| <a name="input_evs_kms_agency_id"></a> [evs\_kms\_agency\_id](#input\_evs\_kms\_agency\_id) | ID of the EVSAccessKMS agency created by the IAM module. Pass module.iam.agency\_ids["evs-kms"] to ensure the agency exists before the encrypted connector disk is created. | `string` | n/a | yes |
| <a name="input_image_id"></a> [image\_id](#input\_image\_id) | Image ID for the connector (Huawei Cloud EulerOS 2.0). The default is for af-north-1; image IDs differ per region. Changing it rebuilds the connector. | `string` | `"3d423336-c471-441e-99f7-fab580450739"` | no |
| <a name="input_install_hss_agent"></a> [install\_hss\_agent](#input\_install\_hss\_agent) | Install the Huawei HSS agent (hostguard) on the connector at first boot. Off by default; production turns it on. | `bool` | `false` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | Huawei Cloud region containing the CSMS secret and ECS instance. | `string` | `"af-north-1"` | no |
| <a name="input_ssh_cidrs"></a> [ssh\_cidrs](#input\_ssh\_cidrs) | IPv4 CIDRs allowed to connect to SSH. Leave empty to disable SSH ingress. | `list(string)` | `[]` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | ID of the private subnet used by the connector ECS instance. | `string` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | ID of the VPC returned by the Network module. | `string` | n/a | yes |
| <a name="input_wazuh_agent_version"></a> [wazuh\_agent\_version](#input\_wazuh\_agent\_version) | Wazuh agent version (4.x.y). It must not be newer than the manager. | `string` | `"4.14.6"` | no |
| <a name="input_wazuh_manager"></a> [wazuh\_manager](#input\_wazuh\_manager) | Wazuh manager address the connector's agent enrolls with, for example wazuh.example.com in production. Leave empty to install no Wazuh agent. | `string` | `""` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cloudflare_tunnel_token_secret_name"></a> [cloudflare\_tunnel\_token\_secret\_name](#output\_cloudflare\_tunnel\_token\_secret\_name) | CSMS secret containing the Cloudflare Tunnel token. |
| <a name="output_ecs_agency_name"></a> [ecs\_agency\_name](#output\_ecs\_agency\_name) | IAM agency created for the ECS to read the Cloudflare CSMS secret. |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | ID of the Cloudflare Tunnel ECS connector. |
| <a name="output_instance_name"></a> [instance\_name](#output\_instance\_name) | Name of the Cloudflare Tunnel ECS connector. |
| <a name="output_kms_key_id"></a> [kms\_key\_id](#output\_kms\_key\_id) | KMS key ID used by the system disk and CSMS secret. |
| <a name="output_private_ip"></a> [private\_ip](#output\_private\_ip) | Private IPv4 address assigned to the connector. |
| <a name="output_security_group_id"></a> [security\_group\_id](#output\_security\_group\_id) | ID of the connector security group. |
| <a name="output_selected_image"></a> [selected\_image](#output\_selected\_image) | ECS image used by the connector. |
| <a name="output_ssh_keypair_name"></a> [ssh\_keypair\_name](#output\_ssh\_keypair\_name) | Huawei ECS key pair name. |
| <a name="output_ssh_private_key_secret_name"></a> [ssh\_private\_key\_secret\_name](#output\_ssh\_private\_key\_secret\_name) | CSMS secret containing the generated SSH private key. |
