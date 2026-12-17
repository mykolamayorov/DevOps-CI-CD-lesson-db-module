# DevOps CI/CD Lesson: Terraform Database Module

## Overview

This project implements a reusable Terraform module for AWS relational databases.

The module supports:

- Standard Amazon RDS PostgreSQL or MySQL
- Amazon Aurora PostgreSQL or MySQL
- Conditional database creation using `use_aurora`
- DB Subnet Group
- Database Security Group
- Database Parameter Groups
- Configurable database engine, version, instance class, and Multi-AZ
- Configurable backup retention
- AWS-managed database credentials
- Database connection outputs

## Project Structure

```text
DevOps-CI-CD-lesson-db-module/
├── main.tf
├── variables.tf
├── outputs.tf
├── backend.tf
├── README.md
└── modules/
    ├── s3-backend/
    ├── vpc/
    ├── ecr/
    ├── eks/
    ├── jenkins/
    ├── argo_cd/
    └── rds/
        ├── rds.tf
        ├── aurora.tf
        ├── shared.tf
        ├── variables.tf
        ├── outputs.tf
        ├── locals.tf
        └── providers.tf
```

## Requirements

- Terraform >= 1.5.0
- AWS Provider ~> 6.0
- AWS CLI configured
- Existing AWS VPC
- At least two private subnets in different Availability Zones

## Module Usage

### Standard RDS PostgreSQL

```hcl
module "rds" {
  source = "./modules/rds"

  name                    = "lesson-db"
  use_aurora              = false
  engine                  = "postgres"
  engine_version          = "16.16"
  instance_class          = "db.t3.micro"
  multi_az                = false
  backup_retention_period = 7

  db_name  = "appdb"
  username = "dbadmin"

  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnet_ids

  allowed_cidr_blocks = ["10.0.0.0/16"]

  tags = {
    Project = "lesson-db-module"
  }
}
```

When `password = null`, AWS manages the master password using Secrets Manager.

### Aurora PostgreSQL

Change the database configuration:

```hcl
use_aurora     = true
engine         = "postgres"
engine_version = "16.15"
instance_class = "db.t4g.medium"
```

Terraform creates an Aurora cluster with one writer instance.

### Standard RDS MySQL

```hcl
use_aurora     = false
engine         = "mysql"
engine_version = "8.0.46"
instance_class = "db.t3.micro"
```

### Aurora MySQL

```hcl
use_aurora     = true
engine         = "mysql"
engine_version = "8.0.mysql_aurora.3.14.0"
instance_class = "db.t4g.medium"
```

The selected engine version and instance class must be supported in the AWS region.

Conventional Aurora deployments require an AWS account that permits full Aurora configuration. AWS Free Plan supports Aurora PostgreSQL Express, which does not support the custom VPC networking required by this module.

## Module Variables

| Variable | Type | Default | Description |
|---|---|---|---|
| use_aurora | bool | false | Select Aurora or standard RDS |
| name | string | lesson-db | Database resource name prefix |
| engine | string | postgres | PostgreSQL or MySQL |
| engine_version | string | null | Database engine version |
| instance_class | string | db.t3.micro | Database instance class |
| multi_az | bool | false | Enable Multi-AZ for standard RDS |
| allocated_storage | number | 20 | Standard RDS storage in GiB |
| db_name | string | appdb | Initial database name |
| username | string | dbadmin | Database administrator username |
| password | string | null | Master password or AWS-managed credentials |
| vpc_id | string | Required | VPC identifier |
| subnet_ids | list(string) | Required | Database subnet identifiers |
| allowed_cidr_blocks | list(string) | [] | Allowed database client CIDRs |
| tags | map(string) | {} | AWS resource tags |
| parameter_group_family | string | null | Optional Parameter Group family override |
| backup_retention_period | number | 7 | Backup retention in days: 0-35 for RDS, 1-35 for Aurora |

## Database Parameters

### PostgreSQL

- max_connections = 100
- log_statement = ddl
- work_mem = 4096

### MySQL

- max_connections = 100
- slow_query_log = 1

Parameter application methods are configured according to database engine requirements.

## Module Outputs

| Output | Description |
|---|---|
| endpoint | Database connection hostname |
| port | Database connection port |
| identifier | RDS instance or Aurora cluster identifier |
| engine | Database engine |

## Switching Database Types

To switch between standard RDS and Aurora:

```hcl
use_aurora = true
```

To select PostgreSQL:

```hcl
engine = "postgres"
```

To select MySQL:

```hcl
engine = "mysql"
```

To change the database instance class:

```hcl
instance_class = "db.t4g.medium"
```

To enable Multi-AZ for standard RDS:

```hcl
multi_az = true
```

Multi-AZ for Aurora is managed differently through cluster instances.

### Backup Retention

For temporary standard RDS testing on AWS Free Plan:

```hcl
backup_retention_period = 0
```

This disables automated backups and is not recommended for production.

For Aurora, backup retention must be at least 1 day.

The default module value is 7 days.

In the root configuration, use `db_backup_retention_period` to control this setting.

## Terraform Validation

Initialize Terraform:

```bash
terraform init -backend=false
```

Format Terraform files:

```bash
terraform fmt -recursive
```

Validate the configuration:

```bash
terraform validate
```

These commands do not create AWS infrastructure.

## Terraform Backend

The project includes `backend.tf` with an example S3 and DynamoDB backend configuration.

The backend is intentionally disabled for local validation.

Before enabling remote state, configure an existing S3 bucket and appropriate state-locking mechanism.

## Security

- Databases are configured without public access.
- Network access is controlled by Security Group rules.
- Database storage encryption is enabled.
- AWS Secrets Manager can manage master database credentials.
- Database passwords should not be committed to Git.

## Deployment

This homework focuses on Terraform module implementation and validation.

AWS infrastructure should only be deployed after supplying valid networking inputs, selecting compatible database versions and instance classes, and reviewing the Terraform plan.

## Submission

GitHub branch: `lesson-db-module`
