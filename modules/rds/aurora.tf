resource "aws_rds_cluster" "main" {
  count = var.use_aurora ? 1 : 0

  cluster_identifier = "${var.name}-aurora"

  engine         = var.engine == "postgres" ? "aurora-postgresql" : "aurora-mysql"
  engine_version = var.engine_version

  database_name   = var.db_name
  master_username = var.username
  master_password = var.password

  manage_master_user_password = var.password == null

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]

  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.aurora[0].name

  backup_retention_period = var.backup_retention_period
  storage_encrypted       = true

  skip_final_snapshot = true
  deletion_protection = false

  tags = var.tags
}

resource "aws_rds_cluster_instance" "writer" {
  count = var.use_aurora ? 1 : 0

  identifier         = "${var.name}-aurora-writer"
  cluster_identifier = aws_rds_cluster.main[0].id

  instance_class = var.instance_class
  engine         = aws_rds_cluster.main[0].engine
  engine_version = aws_rds_cluster.main[0].engine_version

  db_subnet_group_name = aws_db_subnet_group.main.name

  db_parameter_group_name = aws_db_parameter_group.aurora[0].name

  publicly_accessible = false

  tags = var.tags
}
