resource "aws_db_subnet_group" "main" {
  lifecycle {
    precondition {
      condition = (
        var.engine != "mysql" ||
        var.engine_version == null ||
        (
          local.mysql_family_version != null &&
          (!var.use_aurora || local.mysql_family_version != "9.7")
        )
      )
      error_message = "Unsupported MySQL engine version for the selected RDS or Aurora mode."
    }
  }
  name       = "${var.name}-subnet-group"
  subnet_ids = var.subnet_ids

  description = "Database subnet group for ${var.name}"

  tags = merge(var.tags, {
    Name = "${var.name}-subnet-group"
  })
}

locals {
  db_port = var.engine == "postgres" ? 5432 : 3306
}

resource "aws_security_group" "database" {
  name        = "${var.name}-db-sg"
  description = "Security group for ${var.name} database"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name}-db-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "database" {
  for_each = toset(var.allowed_cidr_blocks)

  security_group_id = aws_security_group.database.id
  cidr_ipv4         = each.value
  from_port         = local.db_port
  to_port           = local.db_port
  ip_protocol       = "tcp"

  description = "Database access from approved CIDR"
}

resource "aws_vpc_security_group_egress_rule" "database" {
  security_group_id = aws_security_group.database.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  description = "Allow outbound traffic"
}

# Parameter group for standard RDS
resource "aws_db_parameter_group" "rds" {
  count = var.use_aurora ? 0 : 1

  dynamic "parameter" {
    for_each = var.engine == "postgres" ? {
      max_connections = "100"
      log_statement   = "ddl"
      work_mem        = "4096"
      } : {
      max_connections = "100"
      slow_query_log  = "1"
    }

    content {
      name         = parameter.key
      value        = parameter.value
      apply_method = var.engine == "postgres" && parameter.key == "max_connections" ? "pending-reboot" : "immediate"
    }
  }

  name_prefix = "${var.name}-rds-"
  family      = local.parameter_group_family

  tags = var.tags

  lifecycle {
    create_before_destroy = true
  }
}

# Cluster parameter group for Aurora
resource "aws_rds_cluster_parameter_group" "aurora" {
  count = var.use_aurora ? 1 : 0

  name_prefix = "${var.name}-aurora-cluster-"
  family      = local.parameter_group_family

  dynamic "parameter" {
    for_each = var.engine == "postgres" ? {
      max_connections = "100"
    } : { max_connections = "100" }

    content {
      name         = parameter.key
      value        = parameter.value
      apply_method = var.engine == "postgres" ? "pending-reboot" : "immediate"
    }
  }

  tags = var.tags

  lifecycle {
    create_before_destroy = true
  }
}

# Instance parameter group for Aurora
resource "aws_db_parameter_group" "aurora" {
  count = var.use_aurora ? 1 : 0

  name_prefix = "${var.name}-aurora-instance-"
  family      = local.parameter_group_family

  dynamic "parameter" {
    for_each = var.engine == "postgres" ? {
      log_statement = "ddl"
      work_mem      = "4096"
    } : { slow_query_log = "1" }

    content {
      name         = parameter.key
      value        = parameter.value
      apply_method = "immediate"
    }
  }

  tags = var.tags

  lifecycle {
    create_before_destroy = true
  }
}
