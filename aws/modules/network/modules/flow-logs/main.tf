# ------------------------------------------------------------------
# Network / Flow Logs module: resources
# ------------------------------------------------------------------

# ==================================================================
# Flow Log Group
# ==================================================================

resource "aws_cloudwatch_log_group" "flow_logs" {
  name = "${local.base_name}-${var.scope}-vpc-flow-logs"
}

# ==================================================================
# IAM Role
# ==================================================================

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "flow_logs_role" {
  name               = "${local.base_name}-${var.scope}-flow-logs-iam-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

data "aws_iam_policy_document" "vpc_flow_logs_doc" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "flow_logs_iam_policy" {
  name   = "${local.base_name}-${var.scope}-flow-logs-policy"
  role   = aws_iam_role.flow_logs_role.id
  policy = data.aws_iam_policy_document.vpc_flow_logs_doc.json
}

# ==================================================================
# Flow Log
# ==================================================================

resource "aws_flow_log" "vpc_flow_logs" {
  iam_role_arn    = aws_iam_role.flow_logs_role.arn
  log_destination = aws_cloudwatch_log_group.flow_logs.arn
  traffic_type    = "ALL"
  vpc_id          = var.vpc_id

  # The double dash in Name is intentional — legacy tag value.
  tags = {
    Name        = "${local.base_name}-${var.scope}--vpc-flow-logs"
    Environment = var.environment
    Scope       = var.scope
  }
}
