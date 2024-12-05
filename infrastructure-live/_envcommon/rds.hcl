locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  # Extract out common variables for reuse
  env = local.environment_vars.locals.environment
  region = local.region_vars.locals.aws_region

  # Expose the base source URL so different versions of the module can be deployed in different environments.
  base_source_url = "git::https://gitlab.com/matrix7742243/matrix-infra.git//infrastructure-modules/rds"
}

# ---------------------------------------------------------------------------------------------------------------------
# MODULE PARAMETERS
# These are the variables we have to pass in to use the module. This defines the parameters that are common across all
# environments.
# ---------------------------------------------------------------------------------------------------------------------


# --- Module invocation --- #
dependency "vpc" {
  config_path = "${get_terragrunt_dir()}/../vpc"
  mock_outputs = {
    vpc_id="vpc-1"
    db_subnet_ids=["private-subnet-db-1", "private-subnet-db-2"]
  }
}

inputs = {
  env = local.env
  vpc_id        = dependency.vpc.outputs.vpc_id
  db_subnet_ids = dependency.vpc.outputs.db_subnet_ids
  db_name       = "synapse"
  lambda_zip_file = find_in_parent_folders("assets/db_bootstrap.zip")
  lambda_handler = "bootstrap.lambda_handler"
  lambda_runtime = "python3.11"
}