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
  env = include.env.locals.env
  vpc_id = dependency.vpc.outputs.vpc_id
  public_subnets_id = dependency.vpc.outputs.public_subnets_id
  authorized_ips= ["89.226.205.217/32","192.168.1.17/32"]
  ec2_bastion_private_key_path="../../../../ssh/bastion-ssh"
  ec2_bastion_public_key_path="../../../../ssh/bastion-ssh.pub"
}

# --- Module invocation---
terraform {
  source = "../../../infrastructure-modules/bastion"
}