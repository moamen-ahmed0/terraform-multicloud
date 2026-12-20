## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.75.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.75.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_flow_logs"></a> [flow\_logs](#module\_flow\_logs) | ./modules/flow-logs | n/a |
| <a name="module_nat"></a> [nat](#module\_nat) | ./modules/nat | n/a |
| <a name="module_route_tables"></a> [route\_tables](#module\_route\_tables) | ./modules/route-tables | n/a |
| <a name="module_subnets"></a> [subnets](#module\_subnets) | ./modules/subnets | n/a |
| <a name="module_vpc"></a> [vpc](#module\_vpc) | ./modules/vpc | n/a |
| <a name="module_vpn_subnets"></a> [vpn\_subnets](#module\_vpn\_subnets) | ./modules/vpn-subnets | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_vpc_endpoint.s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_endpoint) | resource |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_create_s3_vpc_endpoint"></a> [create\_s3\_vpc\_endpoint](#input\_create\_s3\_vpc\_endpoint) | Create an S3 gateway VPC endpoint attached to all module route tables. | `bool` | `false` | no |
| <a name="input_eks_cluster_name"></a> [eks\_cluster\_name](#input\_eks\_cluster\_name) | EKS cluster name. When set, the eks\_nodes subnets get the kubernetes.io/cluster/&lt;name&gt; = shared tag. | `string` | `null` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name, used in resource names (e.g. staging). | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_s3_endpoint_additional_route_table_ids"></a> [s3\_endpoint\_additional\_route\_table\_ids](#input\_s3\_endpoint\_additional\_route\_table\_ids) | Extra route table IDs (created outside this module) to attach to the S3 gateway endpoint. | `list(string)` | `[]` | no |
| <a name="input_subnet_names"></a> [subnet\_names](#input\_subnet\_names) | Which subnet (a key of the subnets file) plays each role. public also holds the NAT gateway. | <pre>object({<br/>    public      = optional(string, "public-subnet")<br/>    internal_lb = optional(string, "internal-lb-subnet")<br/>    eks_nodes   = optional(list(string), ["workload-subnet"])<br/>  })</pre> | `{}` | no |
| <a name="input_subnets_file"></a> [subnets\_file](#input\_subnets\_file) | Path to the YAML subnet plan: subnets, vpn\_subnets and associations (see example/subnets.yaml). | `string` | n/a | yes |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR block of the VPC. | `string` | `"10.0.0.0/16"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_internet_gateway_id"></a> [internet\_gateway\_id](#output\_internet\_gateway\_id) | Internet gateway ID. |
| <a name="output_nat_gateway_id"></a> [nat\_gateway\_id](#output\_nat\_gateway\_id) | NAT gateway ID. |
| <a name="output_route_table_ids"></a> [route\_table\_ids](#output\_route\_table\_ids) | Map of route table name to ID. |
| <a name="output_s3_vpc_endpoint_id"></a> [s3\_vpc\_endpoint\_id](#output\_s3\_vpc\_endpoint\_id) | S3 gateway VPC endpoint ID (null if not created). |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | Map of subnet name to its subnet IDs (one per availability zone). |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | VPC ID. |
| <a name="output_vpn_gateway_id"></a> [vpn\_gateway\_id](#output\_vpn\_gateway\_id) | VPN gateway ID. |
| <a name="output_vpn_subnet_ids"></a> [vpn\_subnet\_ids](#output\_vpn\_subnet\_ids) | Map of VPN peer to its subnet IDs. |
