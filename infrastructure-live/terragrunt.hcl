locals {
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
    region         = "eu-central-1"
    encrypt        = true
    dynamodb_table = "matrix-tf-lock-table"
    s3_bucket_tags      = local.remote_state_tags
    dynamodb_table_tags = local.remote_state_tags
  }
}

generate "provider" {
  path = "provider.tf"
  if_exists = "overwrite_terragrunt"

  contents = <<EOF
provider "aws" {
    region = "eu-central-1"
}
EOF
}