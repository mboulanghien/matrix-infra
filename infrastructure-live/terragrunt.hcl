locals {
  aws_region = "eu-central-1"
  remote_state_tags = {
      "Description" = "Backend Terraform - stockage des états.",
      "ManagedBy"   = "Terragrunt"
  }
}

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
  config = {
    bucket         = "matrix-tf-state"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.aws_region
    encrypt        = true
    dynamodb_table = "matrix-tf-lock-table"
    s3_bucket_tags      = local.remote_state_tags
    dynamodb_table_tags = local.remote_state_tags
  }
}

generate "versions" {
  path      = "versions.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70.0"
    }
  }
}
EOF
}

generate "provider" {
  path = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
provider "aws" {
    region = "${local.aws_region}"
}
EOF
}

inputs = {
  region = local.aws_region
}