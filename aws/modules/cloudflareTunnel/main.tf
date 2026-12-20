# ------------------------------------------------------------------
# Cloudflare Tunnel module: resources
# ------------------------------------------------------------------

# ==================================================================
# Data Sources
# ==================================================================
data "aws_region" "current" {}
data "aws_partition" "current" {}

data "aws_subnet" "selected" {
  id = var.subnet_id
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# ==================================================================
# KMS Key (token secret and root volume)
# ==================================================================
resource "aws_kms_key" "this" {
  description             = "Encrypts the ${local.name} token secret and root volume"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  tags                    = local.common_tags
}

resource "aws_kms_alias" "this" {
  name          = "alias/${local.name}"
  target_key_id = aws_kms_key.this.key_id
}

# ==================================================================
# Tunnel Token Secret
# ==================================================================
# Created with a placeholder. Put the real Cloudflare token in Secrets
# Manager by hand; ignore_changes keeps Terraform from overwriting it.
resource "aws_secretsmanager_secret" "token" {
  name                    = "${local.name}-token"
  description             = "Cloudflare Tunnel token for ${local.name}"
  kms_key_id              = aws_kms_key.this.arn
  recovery_window_in_days = var.secret_recovery_window_days
  tags                    = local.common_tags
}

resource "aws_secretsmanager_secret_version" "token" {
  secret_id     = aws_secretsmanager_secret.token.id
  secret_string = local.token_placeholder

  lifecycle {
    ignore_changes = [secret_string]
  }
}

# ==================================================================
# IAM Role (SSM access + read the token)
# ==================================================================
data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = local.name
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = local.common_tags
}

# Shell access through SSM Session Manager: no SSH key, no open port
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_iam_policy_document" "read_token" {
  statement {
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [aws_secretsmanager_secret.token.arn]
  }

  statement {
    actions   = ["kms:Decrypt"]
    resources = [aws_kms_key.this.arn]
  }
}

resource "aws_iam_role_policy" "read_token" {
  name   = "read-tunnel-token"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.read_token.json
}

resource "aws_iam_instance_profile" "this" {
  name = local.name
  role = aws_iam_role.this.name
  tags = local.common_tags
}

# ==================================================================
# Security Group (no inbound; cloudflared only dials out)
# ==================================================================
resource "aws_security_group" "this" {
  name        = "${local.name}-sg"
  description = "Cloudflare Tunnel connector: outbound only"
  vpc_id      = var.vpc_id
  tags        = merge(local.common_tags, { Name = "${local.name}-sg" })
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.this.id
  description       = "Packages, AWS APIs and Cloudflare edge"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# ==================================================================
# Connector Instance
# ==================================================================
resource "aws_instance" "this" {
  ami                    = coalesce(var.ami_id, data.aws_ssm_parameter.al2023.insecure_value)
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.this.id]
  iam_instance_profile   = aws_iam_instance_profile.this.name

  user_data                   = local.user_data
  user_data_replace_on_change = true

  # IMDSv2 only
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = var.root_volume_size
    encrypted   = true
    kms_key_id  = aws_kms_key.this.arn
  }

  tags = merge(local.common_tags, { Name = local.name })

  lifecycle {
    # A new AMI release does not rebuild the connector; set ami_id to move on.
    ignore_changes = [ami]

    precondition {
      condition     = data.aws_subnet.selected.vpc_id == var.vpc_id
      error_message = "The selected subnet does not belong to the supplied VPC."
    }
  }

  depends_on = [aws_iam_role_policy.read_token]
}
