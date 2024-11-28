locals {
  aws_region = "eu-west-3"
  availability_zones_id = ["euw3-az1", "euw3-az2"] 
  availability_zones   = ["eu-west-3a", "eu-west-3b"]
  remote_state_tags = {
      "managedBy"   = "Terragrunt"
  }
}

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
  config = {
    bucket         = "matrix-terraform-state"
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
    flux = {
      source  = "fluxcd/flux"
      version = ">= 1.2"
    }
    gitlab = {
      source  = "gitlabhq/gitlab"
      version = ">= 16.10"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0"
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
  availability_zones = local.availability_zones
  availability_zones_id = local.availability_zones_id
}