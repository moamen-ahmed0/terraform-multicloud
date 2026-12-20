# ------------------------------------------------------------------
# SNS/SQS / SQS module: resources
# ------------------------------------------------------------------

# ============================================================================
# SQS QUEUES
# ============================================================================

# Dead Letter Queue
resource "aws_sqs_queue" "dlq" {
  name                       = "${var.name}-sqs-dlq"
  visibility_timeout_seconds = var.visibility_timeout_seconds
  max_message_size           = var.max_message_size
  message_retention_seconds  = var.message_retention_seconds
  delay_seconds              = var.delay_seconds
  receive_wait_time_seconds  = var.receive_wait_time_seconds
  kms_master_key_id          = var.kms_key_id

  tags = merge(
    var.tags,
    {
      Name        = "${var.name}-sqs-dlq"
      Environment = var.environment
    }
  )
}

# Main SQS Queue
resource "aws_sqs_queue" "main" {
  name                       = "${var.name}-sqs"
  visibility_timeout_seconds = var.visibility_timeout_seconds
  message_retention_seconds  = var.message_retention_seconds
  delay_seconds              = var.delay_seconds
  max_message_size           = var.max_message_size
  receive_wait_time_seconds  = var.receive_wait_time_seconds
  kms_master_key_id          = var.kms_key_id

  # Dead Letter Queue configuration
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = var.max_receive_count
  })

  tags = merge(
    var.tags,
    {
      Name        = "${var.name}-sqs"
      Environment = var.environment
    }
  )
}


# ============================================================================
# SQS QUEUES CONSUME IAM POLICY
# ============================================================================

resource "aws_iam_policy" "sqs_consume_policy" {
  name        = "${var.name}-sqs-consume-policy"
  description = "Policy to allow consuming messages from ${var.name} SQS queue"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
          "sqs:GetQueueUrl",
          "sqs:ChangeMessageVisibility"
        ]
        Resource = aws_sqs_queue.main.arn
      },
      {
        Action = [
          "kms:GenerateDataKey",
          "kms:Decrypt"
        ]
        Resource = [
          var.kms_key_arn
        ]
        Effect = "Allow"
      }

    ]
  })
}

# ============================================================================
# SQS POLICIES
# ============================================================================

# Attach the policy to the SQS queue
resource "aws_sqs_queue_policy" "main" {
  queue_url = aws_sqs_queue.main.id

  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "__default_policy_ID"
    Statement = [
      {
        Sid    = "__owner_statement"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.account_id}:root"
        }
        Action   = "SQS:*"
        Resource = aws_sqs_queue.main.arn
      },
      {
        Sid    = "topic-subscription-${var.sns_topic_arn}"
        Effect = "Allow"
        Principal = {
          AWS = "*"
        }
        Action   = "SQS:SendMessage"
        Resource = aws_sqs_queue.main.arn
        Condition = {
          ArnLike = {
            "aws:SourceArn" = var.sns_topic_arn
          }
        }
      }
    ]
  })
}


# ============================================================================
# SQS REDRIVE POLICY
# ============================================================================

# Allow main queue to send failed messages to DLQ
resource "aws_sqs_queue_redrive_allow_policy" "dlq" {
  queue_url = aws_sqs_queue.dlq.id

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.main.arn]
  })
}