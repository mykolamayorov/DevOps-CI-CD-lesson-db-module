variable "use_aurora" {
  description = "Create Aurora cluster instead of a standard RDS instance"
  type        = bool
  default     = false
}

variable "name" {
  description = "Name prefix for database resources"
  type        = string
  default     = "lesson-db"
}

variable "engine" {
  description = "Database engine: postgres or mysql"
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["postgres", "mysql"], var.engine)
    error_message = "Engine must be postgres or mysql."
  }
}

variable "engine_version" {
  description = "Database engine version. Null uses the AWS default"
  type        = string
  default     = null
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "multi_az" {
  description = "Enable Multi-AZ for standard RDS"
  type        = bool
  default     = false
}

variable "allocated_storage" {
  description = "Allocated storage in GiB for standard RDS"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "appdb"
}

variable "username" {
  description = "Master database username"
  type        = string
  default     = "dbadmin"
}

variable "password" {
  description = "Master database password"
  type        = string
  sensitive   = true
  default     = null
}

variable "vpc_id" {
  description = "VPC ID where database resources will be created"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for the database subnet group"
  type        = list(string)
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to connect to the database"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to database resources"
  type        = map(string)
  default     = {}
}

variable "parameter_group_family" {
  description = "Parameter group family matching the selected database engine and version"
  type        = string
  default     = null
}

variable "backup_retention_period" {
  description = "Backup retention in days. Use 0 for standard RDS Free Plan testing; Aurora requires at least 1 day."
  type        = number
  default     = 7

  validation {
    condition = (
      var.backup_retention_period >= (var.use_aurora ? 1 : 0) &&
      var.backup_retention_period <= 35
    )
    error_message = "Backup retention must be between 0 and 35 days."
  }
}
