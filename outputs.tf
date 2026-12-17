output "db_endpoint" {
  description = "Database connection endpoint"
  value       = module.rds.endpoint
}

output "db_port" {
  description = "Database connection port"
  value       = module.rds.port
}

output "db_identifier" {
  description = "RDS instance or Aurora cluster identifier"
  value       = module.rds.identifier
}

output "db_engine" {
  description = "Database engine"
  value       = module.rds.engine
}
