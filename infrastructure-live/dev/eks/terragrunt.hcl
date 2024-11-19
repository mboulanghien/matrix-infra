# --- Init ---

terraform {
  source = "../../../infrastructure-modules/eks"
}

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
    private_subnets_eks_id = ["10.0.3.0/24", "10.0.4.0/24"]
    vpc_cidr_block = ["10.0.0.0/16"]

  }
}

inputs = {
  vpc_id = dependency.vpc.outputs.vpc_id
  private_subnets_eks_id = dependency.vpc.outputs.private_subnets_eks_id
  vpc_cidr_block = dependency.vpc.outputs.vpc_cidr_block
}
