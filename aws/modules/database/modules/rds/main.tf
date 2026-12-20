# ------------------------------------------------------------------
# Database / RDS module: resources
# ------------------------------------------------------------------

# ==================================================================
# RDS Module
# ==================================================================

# ==================================================================
# Secrets Manager
# ==================================================================
# Skipped for an adopted database. RDS never returns a master password, so a
# managed one is always a fresh random value written over the live credentials.

resource "random_password" "master_password" {
  count = var.adopt.manage_master_password ? 1 : 0

  length  = 16
  special = false
}

resource "aws_secretsmanager_secret" "rds_credentials" {
  count = var.adopt.manage_master_password ? 1 : 0

  name                    = "/${lower(local.base_name)}/rds/${var.scope}"
  recovery_window_in_days = var.secret_recovery_window_in_days
  tags                    = local.common_tags
}

resource "aws_secretsmanager_secret_version" "rds_credentials" {
  count = var.adopt.manage_master_password ? 1 : 0

  secret_id = aws_secretsmanager_secret.rds_credentials[0].id
  secret_string = jsonencode({
    username = aws_db_instance.db.username
    password = random_password.master_password[0].result
    engine   = var.db_instance.engine
    host     = aws_db_instance.db.address
    port     = aws_db_instance.db.port
    db_arn   = aws_db_instance.db.arn
  })
}

# ==================================================================
# Security Group
# ==================================================================

resource "aws_security_group" "rds_security_group" {
  count = local.create_security_group ? 1 : 0

  description = "${var.environment} ${var.scope} security group."
  name_prefix = "${local.base_name}-${var.scope}-"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = local.db_port
    to_port     = local.db_port
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  # Terraform removes AWS's default allow-all egress, so the instance can't dial
  # out. A database that replicates from a source (e.g. after a DR switchover)
  # needs this. No block when the list is empty, so egress stays untouched.
  dynamic "egress" {
    for_each = length(var.egress_cidr_blocks) > 0 ? [1] : []
    content {
      from_port   = local.db_port
      to_port     = local.db_port
      protocol    = "tcp"
      cidr_blocks = var.egress_cidr_blocks
    }
  }

  tags = merge(local.common_tags, {
    Name = "${local.base_name}-${var.scope}-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# Database Subnet Group
# ==================================================================

resource "aws_db_subnet_group" "subnet_group" {
  count = local.create_subnet_group ? 1 : 0

  name        = lower("${local.base_name}_${var.scope}_db_subnet_group")
  description = "Allowed subnets for ${var.environment} ${var.scope} RDS DB instance"
  subnet_ids  = var.subnet_ids

  tags = merge(local.common_tags, {
    Name = "${local.base_name}-${var.scope}-db-Subnet-Group"
  })
}

# ==================================================================
# Option Group
# ==================================================================
# name_prefix, not name: create_before_destroy needs a free name to build into.

resource "aws_db_option_group" "custom" {
  count = local.create_option_group ? 1 : 0

  name_prefix              = "${local.identifier}-options-"
  engine_name              = var.db_instance.engine
  major_engine_version     = local.engine_major_minor
  option_group_description = "Custom option group for ${local.identifier}"

  dynamic "option" {
    for_each = var.options
    content {
      option_name = option.value.option_name
      port        = option.value.port

      dynamic "option_settings" {
        for_each = option.value.option_settings
        content {
          name  = option_settings.value.name
          value = option_settings.value.value
        }
      }
    }
  }

  tags = merge(local.common_tags, {
    Name = "${local.identifier}-options"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# Parameter Group
# ==================================================================

resource "aws_db_parameter_group" "custom" {
  count = local.create_parameter_group ? 1 : 0

  name_prefix = "${local.identifier}-params-"
  family      = local.parameter_group_family
  description = "Custom parameter group for ${local.identifier}"

  dynamic "parameter" {
    for_each = var.parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = merge(local.common_tags, {
    Name = "${local.identifier}-params"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# RDS Instance
# ==================================================================

resource "aws_db_instance" "db" {
  identifier                      = local.identifier
  engine                          = var.db_instance.engine
  engine_version                  = var.db_instance.engine_version
  instance_class                  = var.db_instance.instance_class
  allocated_storage               = var.db_instance.allocated_storage
  storage_type                    = var.db_instance.storage_type
  max_allocated_storage           = var.db_instance.max_allocated_storage
  storage_encrypted               = var.db_instance.storage_encrypted
  db_subnet_group_name            = local.subnet_group_name
  vpc_security_group_ids          = local.security_group_ids
  username                        = local.master_username
  password                        = one(random_password.master_password[*].result)
  multi_az                        = var.db_instance.multi_az
  deletion_protection             = var.db_instance.deletion_protection
  backup_retention_period         = var.db_instance.backup_retention_period
  backup_window                   = var.db_instance.backup_window
  copy_tags_to_snapshot           = var.db_instance.copy_tags_to_snapshot
  skip_final_snapshot             = var.db_instance.skip_final_snapshot
  final_snapshot_identifier       = local.final_snapshot_identifier
  snapshot_identifier             = local.snapshot_identifier
  allow_major_version_upgrade     = var.db_instance.allow_major_version_upgrade
  auto_minor_version_upgrade      = var.db_instance.auto_minor_version_upgrade
  apply_immediately               = var.db_instance.apply_immediately
  maintenance_window              = var.db_instance.maintenance_window
  parameter_group_name            = local.parameter_group_name
  option_group_name               = local.option_group_name
  enabled_cloudwatch_logs_exports = local.enabled_cloudwatch_logs_exports

  lifecycle {
    # No create_before_destroy: the fixed identifier means a replacement can
    # never be built while the old instance still exists.
    ignore_changes = [
      username,
      snapshot_identifier,
    ]

    # AWS rejects this at create time, halfway through an apply.
    precondition {
      condition     = var.db_instance.engine != "mysql" || length(local.master_username) <= 16
      error_message = "MySQL master username '${local.master_username}' exceeds 16 characters. Shorten environment to 10 or fewer, or set adopt.master_username."
    }
  }

  tags = merge(local.common_tags, {
    Name = "${local.base_name}-${var.scope}-db"
  })
}
