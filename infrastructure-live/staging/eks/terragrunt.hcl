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
    private_subnets_eks_id = ["private-subnet-eks-1", "private-subnet-eks-2"]
    vpc_cidr_block = "10.1.0.0/16"
  }
}

dependency "efs" {
  config_path = "../efs"  
  
  mock_outputs = {
    aws_efs_file_system_id = "efs-1"
    zone_a_mount_target_id = "zone-a-efs"
    zone_b_mount_target_id = "zone-b-efs"
  }
}

# --- Module invocation --- #

inputs = {
  env = include.env.locals.env
  vpc_id = dependency.vpc.outputs.vpc_id
  private_subnets_eks_id = dependency.vpc.outputs.private_subnets_eks_id
  vpc_cidr_block = dependency.vpc.outputs.vpc_cidr_block
  aws_efs_file_system_id = dependency.efs.outputs.aws_efs_file_system_id
  zone_a_mount_target_id = dependency.efs.outputs.zone_a_mount_target_id
  zone_b_mount_target_id = dependency.efs.outputs.zone_b_mount_target_id
  flux_cluster_path="clusters/staging"
}

terraform {
  source = "../../../infrastructure-modules/eks"
}