# --- Init --- #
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
    vpc_id = "vpc-1"
    public_subnets_id = ["public_subnets-1", "public_subnets-2"]
  }
}

inputs = {
  env = include.env.locals.env
  vpc_id = dependency.vpc.outputs.vpc_id
  public_subnets_id = dependency.vpc.outputs.public_subnets_id
}

# --- Module invocation --- #
terraform {
  source = "git::https://gitlab.com/matrix7742243/matrix-infra.git//infrastructure-modules/bastion?ref=1.0.0"
}