# ------------------------------------------------------------------
# SNS/SQS module: resources
# ------------------------------------------------------------------

# ============================================================================
# DATA
# ============================================================================
data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}


# ============================================================================
# Locals
# ============================================================================
locals {
  account_id                 = data.aws_caller_identity.current.account_id
  visibility_timeout_default = lookup(var.visibility_timeout_seconds, "default", 30)
  max_receive_count_default  = lookup(var.max_receive_count, "default", 2)

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "sns-sqs"
    Team        = "platform-infrastructure"
  }
  # Key of each queue in per-queue maps, in the same order as module.sqs
  queue_keys = var.use_multiple_queues ? var.queues : ["default"]
}


# ============================================================================
# KMS KEY
# ============================================================================

resource "aws_kms_key" "sns_sqs_key" {
  description             = "KMS key for encrypting ${local.base_name}-${var.name} SNS and SQS"
  deletion_window_in_days = 10
  enable_key_rotation     = true
  tags                    = local.common_tags

  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "sns-sqs-kms-key-policy"
    Statement = [
      # Root account full access
      {
        Sid    = "EnableRootAccount"
        Effect = "Allow"
        Principal = {
          AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },

      # Allow SNS service to use the key to deliver to SQS
      {
        Sid    = "AllowSNSService"
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action = [
          "kms:GenerateDataKey",
          "kms:Decrypt"
        ]
        Resource = "*"
      },

      # Allow SQS service to use the key to read/write messages
      {
        Sid    = "AllowSQSService"
        Effect = "Allow"
        Principal = {
          Service = "sqs.amazonaws.com"
        }
        Action = [
          "kms:GenerateDataKey",
          "kms:Decrypt"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_kms_alias" "sns_sqs_alias" {
  name          = "alias/${local.base_name}-${var.name}-sns-sqs-key" # Must start with "alias/"
  target_key_id = aws_kms_key.sns_sqs_key.id
}

# ============================================================================
# SNS TOPIC
# ============================================================================

resource "aws_sns_topic" "main" {
  name              = "${local.base_name}-${var.name}-sns"
  fifo_topic        = false
  tracing_config    = "PassThrough"
  kms_master_key_id = aws_kms_key.sns_sqs_key.id

  tags = local.common_tags
}

# ============================================================================
# SNS PUBLISH POLICY
# ============================================================================
# IAM Policy allowing publish to the SNS topic
data "aws_iam_policy_document" "sns_publish_policy" {
  statement {
    actions = [
      "sns:Publish"
    ]
    resources = [
      aws_sns_topic.main.arn
    ]
    effect = "Allow"
  }

  statement {
    actions = [
      "kms:GenerateDataKey",
      "kms:Decrypt"
    ]
    resources = [
      aws_kms_key.sns_sqs_key.arn
    ]
    effect = "Allow"
  }

}

# Create IAM policy
resource "aws_iam_policy" "sns_publish" {
  name        = "${local.base_name}-${var.name}-sns-PublishPolicy"
  description = "Policy to allow publishing to ${local.base_name}-${var.name} SNS topic"
  policy      = data.aws_iam_policy_document.sns_publish_policy.json
  tags        = local.common_tags
}

# ============================================================================
# SQS
# ============================================================================
module "sqs" {
  count                      = var.use_multiple_queues ? length(var.queues) : 1
  source                     = "./modules/sqs"
  name                       = var.use_multiple_queues ? "${local.base_name}-${var.name}-${var.queues[count.index]}" : "${local.base_name}-${var.name}"
  environment                = var.environment
  account_id                 = local.account_id
  sns_topic_arn              = aws_sns_topic.main.arn
  kms_key_id                 = aws_kms_key.sns_sqs_key.id
  kms_key_arn                = aws_kms_key.sns_sqs_key.arn
  visibility_timeout_seconds = var.use_multiple_queues ? lookup(var.visibility_timeout_seconds, var.queues[count.index], local.visibility_timeout_default) : local.visibility_timeout_default
  max_receive_count          = lookup(var.max_receive_count, local.queue_keys[count.index], local.max_receive_count_default)
  tags                       = local.common_tags
}

# ============================================================================
# SNS SUBSCRIPTIONS
# ============================================================================

# Subscribe SQS queue to SNS topic
resource "aws_sns_topic_subscription" "sqs" {
  count     = length(module.sqs)
  topic_arn = aws_sns_topic.main.arn
  protocol  = "sqs"
  endpoint  = module.sqs[count.index].sqs_arn

  filter_policy       = try(var.filter_policies[local.queue_keys[count.index]].policy, null)
  filter_policy_scope = try(var.filter_policies[local.queue_keys[count.index]].scope, null)

  lifecycle {
    # A mistyped key would silently leave the queue unfiltered
    precondition {
      condition     = length(setsubtract(keys(var.filter_policies), local.queue_keys)) == 0
      error_message = "filter_policies has keys that match no queue: ${join(", ", setsubtract(keys(var.filter_policies), local.queue_keys))}. Use \"default\" for one queue, or names from var.queues."
    }
  }
}