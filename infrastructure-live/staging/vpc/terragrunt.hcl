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
  vpc_cidr_block = "10.1.0.0/16"
  public_subnets = ["10.1.1.0/24", "10.1.2.0/24"]
  private_eks_subnets = ["10.1.3.0/24", "10.1.4.0/24"]
  private_db_subnets = ["10.1.5.0/24", "10.1.6.0/24"]
}

terraform {
  source = "git::https://gitlab.com/matrix7742243/matrix-infra.git//infrastructure-modules/vpc?ref=1.0.0"
}