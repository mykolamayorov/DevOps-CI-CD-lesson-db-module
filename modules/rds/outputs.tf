output "endpoint" {
  description = "Database endpoint hostname"
  value       = var.use_aurora ? aws_rds_cluster.main[0].endpoint : aws_db_instance.main[0].address
}

output "port" {
  description = "Database connection port"
  value       = var.use_aurora ? aws_rds_cluster.main[0].port : aws_db_instance.main[0].port
}

output "identifier" {
  description = "RDS instance or Aurora cluster identifier"
  value       = var.use_aurora ? aws_rds_cluster.main[0].cluster_identifier : aws_db_instance.main[0].identifier
}

output "engine" {
  description = "Database engine"
  value       = var.use_aurora ? aws_rds_cluster.main[0].engine : aws_db_instance.main[0].engine
}
