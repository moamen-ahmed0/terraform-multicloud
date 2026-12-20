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
| <a name="module_sqs"></a> [sqs](#module\_sqs) | ./modules/sqs | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_policy.sns_publish](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_kms_alias.sns_sqs_alias](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.sns_sqs_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_sns_topic.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic) | resource |
| [aws_sns_topic_subscription.sqs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic_subscription) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.sns_publish_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name, e.g. staging or production. | `string` | n/a | yes |
| <a name="input_filter_policies"></a> [filter\_policies](#input\_filter\_policies) | SNS filter policy per subscription. Key "default" is for one queue; with multiple queues, keys match var.queues (no fallback). policy is a JSON string. scope is "MessageAttributes" (AWS default when null) or "MessageBody". A queue with no key gets every message. Example: { default = { policy = jsonencode({ type = ["CalculateLimitRequested"] }), scope = "MessageBody" } } | <pre>map(object({<br/>    policy = string<br/>    scope  = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_max_receive_count"></a> [max\_receive\_count](#input\_max\_receive\_count) | Receives before a message moves to the DLQ. Key "default" is used for one queue or as fallback; other keys match var.queues. Empty map or no "default" uses 2. | `map(number)` | `{}` | no |
| <a name="input_name"></a> [name](#input\_name) | Short name of the topic, e.g. "orders". Gives "&lt;base&gt;-orders-sns" and "&lt;base&gt;-orders-sqs". | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for resource names, e.g. "acme" gives "acme-staging-...". Use the same value in every module. Default: no prefix. | `string` | `null` | no |
| <a name="input_queues"></a> [queues](#input\_queues) | Queue names when use\_multiple\_queues is true. Each gets its own queue and DLQ subscribed to the topic. | `list(string)` | `[]` | no |
| <a name="input_use_multiple_queues"></a> [use\_multiple\_queues](#input\_use\_multiple\_queues) | false: one queue. true: one queue per entry in var.queues. | `bool` | `false` | no |
| <a name="input_visibility_timeout_seconds"></a> [visibility\_timeout\_seconds](#input\_visibility\_timeout\_seconds) | Seconds before a hidden message becomes visible again. Key "default" is used for one queue or as fallback; other keys match var.queues. Empty map or no "default" uses 30. | `map(number)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_kms_key_arn"></a> [kms\_key\_arn](#output\_kms\_key\_arn) | ARN of the KMS key that encrypts the topic and queues. |
| <a name="output_queues"></a> [queues](#output\_queues) | Map of queue key -&gt; { arn, url, dlq\_arn, consume\_policy\_arn }. Key is "default" for a single queue. |
| <a name="output_sns_publish_policy_arn"></a> [sns\_publish\_policy\_arn](#output\_sns\_publish\_policy\_arn) | ARN of the IAM policy that allows publishing to the topic. |
| <a name="output_sns_topic_arn"></a> [sns\_topic\_arn](#output\_sns\_topic\_arn) | ARN of the SNS topic. |
