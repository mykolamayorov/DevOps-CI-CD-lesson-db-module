resource "aws_db_instance" "main" {
  count = var.use_aurora ? 0 : 1

  identifier = "${var.name}-rds"

  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"

  db_name  = var.db_name
  username = var.username
  password = var.password

  manage_master_user_password = var.password == null

  multi_az            = var.multi_az
  publicly_accessible = false

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  parameter_group_name   = aws_db_parameter_group.rds[0].name

  backup_retention_period = var.backup_retention_period
  storage_encrypted       = true

  skip_final_snapshot = true
  deletion_protection = false

  tags = var.tags
}
