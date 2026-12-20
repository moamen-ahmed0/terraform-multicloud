# ------------------------------------------------------------------
# SNS/SQS / SQS module: outputs
# ------------------------------------------------------------------

output "sqs_arn" {
  description = "ARN of the queue."
  value       = aws_sqs_queue.main.arn
}

output "sqs_url" {
  description = "URL of the queue."
  value       = aws_sqs_queue.main.url
}

output "dlq_arn" {
  description = "ARN of the dead-letter queue."
  value       = aws_sqs_queue.dlq.arn
}

output "consume_policy_arn" {
  description = "ARN of the IAM policy that allows consuming the queue."
  value       = aws_iam_policy.sqs_consume_policy.arn
}
