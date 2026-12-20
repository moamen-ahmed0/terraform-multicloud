# ------------------------------------------------------------------
# SNS/SQS module: outputs
# ------------------------------------------------------------------

output "sns_topic_arn" {
  description = "ARN of the SNS topic."
  value       = aws_sns_topic.main.arn
}

output "sns_publish_policy_arn" {
  description = "ARN of the IAM policy that allows publishing to the topic."
  value       = aws_iam_policy.sns_publish.arn
}

output "queues" {
  description = "Map of queue key -> { arn, url, dlq_arn, consume_policy_arn }. Key is \"default\" for a single queue."
  value = {
    for i, key in local.queue_keys : key => {
      arn                = module.sqs[i].sqs_arn
      url                = module.sqs[i].sqs_url
      dlq_arn            = module.sqs[i].dlq_arn
      consume_policy_arn = module.sqs[i].consume_policy_arn
    }
  }
}

output "kms_key_arn" {
  description = "ARN of the KMS key that encrypts the topic and queues."
  value       = aws_kms_key.sns_sqs_key.arn
}
