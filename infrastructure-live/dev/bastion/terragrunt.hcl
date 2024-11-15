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
    vpc_id = "vpc-1"
    public_subnets_id = ["public_subnets-1", "public_subnets-2"]
  }
}

inputs = {
  vpc_id = dependency.vpc.outputs.vpc_id
  public_subnets_id = dependency.vpc.outputs.public_subnets_id
}

# --- Data ---
terraform {
  source = "../../../infrastructure-modules/bastion"
}