locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  # Extract out common variables for reuse
  env = local.environment_vars.locals.environment
  region = local.region_vars.locals.aws_region

  # Expose the base source URL so different versions of the module can be deployed in different environments.
  base_source_url = "git::https://gitlab.com/matrix7742243/matrix-infra.git//infrastructure-modules/efs"
}

# ---------------------------------------------------------------------------------------------------------------------
# MODULE PARAMETERS
# These are the variables we have to pass in to use the module. This defines the parameters that are common across all
# environments.
# ---------------------------------------------------------------------------------------------------------------------

dependency "vpc" {
  config_path = "${get_terragrunt_dir()}/../vpc"
  
  mock_outputs = {
    vpc_id = "vpc-1"
    private_subnets_eks_id = ["private-subnet-eks-1", "private-subnet-eks-2"]
    vpc_cidr_block = "10.0.0.0/16"
  }
}

inputs = {
  env = local.env
  vpc_id = dependency.vpc.outputs.vpc_id
  private_subnets_eks_id = dependency.vpc.outputs.private_subnets_eks_id
  vpc_cidr_block = dependency.vpc.outputs.vpc_cidr_block
}