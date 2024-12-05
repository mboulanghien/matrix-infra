# --- Init --- #
include "root" {
  path = find_in_parent_folders()
}

include "env" {
  path           = find_in_parent_folders("env.hcl")
  expose         = true
  merge_strategy = "no_merge"
}

# --- Module invocation --- #
inputs = {
  env             = include.env.locals.env
  vpc_cidr_block = "10.0.0.0/16"
  public_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  private_eks_subnets = ["10.0.3.0/24", "10.0.4.0/24"]
  private_db_subnets = ["10.0.5.0/24", "10.0.6.0/24"]
}

terraform {
  source = "../../../infrastructure-modules/vpc"
}