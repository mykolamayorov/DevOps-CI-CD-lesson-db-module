variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "db_name_prefix" {
  description = "Prefix for database resources"
  type        = string
  default     = "lesson-db"
}

variable "use_aurora" {
  description = "Create Aurora instead of standard RDS"
  type        = bool
  default     = false
}

variable "db_engine" {
  description = "Database engine: postgres or mysql"
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["postgres", "mysql"], var.db_engine)
    error_message = "Database engine must be postgres or mysql."
  }
}

variable "db_engine_version" {
  description = "Database engine version"
  type        = string
  default     = null
}

variable "db_instance_class" {
  description = "Database instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  description = "Enable Multi-AZ for standard RDS"
  type        = bool
  default     = false
}

variable "database_name" {
  description = "Initial database name"
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Database administrator username"
  type        = string
  default     = "dbadmin"
}

variable "db_password" {
  description = "Database administrator password; null enables AWS-managed credentials"
  type        = string
  sensitive   = true
  default     = null
}

variable "vpc_id" {
  description = "VPC ID for database resources"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the DB Subnet Group"
  type        = list(string)
}

variable "allowed_db_cidr_blocks" {
  description = "CIDR blocks permitted to connect to the database"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to database resources"
  type        = map(string)
  default     = {}
}

variable "db_backup_retention_period" {
  description = "Backup retention in days. Use 0 for standard RDS Free Plan testing."
  type        = number
  default     = 7
}
