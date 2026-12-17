# Remote Terraform state backend.
#
# Configure an existing S3 bucket and DynamoDB table
# before enabling remote state.
#
# terraform {
#   backend "s3" {
#     bucket         = "YOUR_TERRAFORM_STATE_BUCKET"
#     key            = "lesson-db-module/terraform.tfstate"
#     region         = "eu-north-1"
#     dynamodb_table = "YOUR_TERRAFORM_LOCK_TABLE"
#     encrypt        = true
#   }
# }
#
# The backend remains disabled for local validation.
