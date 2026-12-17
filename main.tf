terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "rds" {
  source = "./modules/rds"

  name                    = var.db_name_prefix
  use_aurora              = var.use_aurora
  engine                  = var.db_engine
  engine_version          = var.db_engine_version
  instance_class          = var.db_instance_class
  multi_az                = var.db_multi_az
  backup_retention_period = var.db_backup_retention_period

  db_name  = var.database_name
  username = var.db_username
  password = var.db_password

  vpc_id              = var.vpc_id
  subnet_ids          = var.private_subnet_ids
  allowed_cidr_blocks = var.allowed_db_cidr_blocks

  tags = var.tags
}
