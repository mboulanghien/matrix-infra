locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  # Extract out common variables for reuse
  env = local.environment_vars.locals.environment
  region = local.region_vars.locals.aws_region

  # Expose the base source URL so different versions of the module can be deployed in different environments.
  base_source_url = "git::https://gitlab.com/matrix7742243/matrix-infra.git//infrastructure-modules/monitoring"
}

# ---------------------------------------------------------------------------------------------------------------------
# MODULE PARAMETERS
# These are the variables we have to pass in to use the module. This defines the parameters that are common across all
# environments.
# ---------------------------------------------------------------------------------------------------------------------

dependency "eks" {
  config_path = "${get_terragrunt_dir()}/../eks"
  
  mock_outputs = {
    eks_main_name = "eks-cluster"
  }
}

inputs = {
  env = local.env
  eks_main_name = dependency.eks.outputs.eks_main_name
}