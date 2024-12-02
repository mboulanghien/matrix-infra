# --- Init ---
include "root" {
  path = find_in_parent_folders()
}

include "env" {
  path           = find_in_parent_folders("env.hcl")
  expose         = true
  merge_strategy = "no_merge"
}

dependency "vpc" {
  config_path = "../vpc"
  mock_outputs = {
    vpc_id="vpc-1"
    db_subnet_ids=["private-subnet-db-1", "private-subnet-db-2"]
  }
}

# --- Module invocation---
inputs = {
  env           = include.env.locals.env
  vpc_id        = dependency.vpc.outputs.vpc_id
  db_subnet_ids = dependency.vpc.outputs.db_subnet_ids
  db_name       = "synapse"
  lambda_zip_file = find_in_parent_folders("assets/db_bootstrap.zip")
  psycopg2_zip_file = find_in_parent_folders("assets/layer.zip")
  lambda_handler = "bootstrap.lambda_handler"
  lambda_runtime = "python3.11"
}

terraform {
  source = "../../../infrastructure-modules/rds"
}