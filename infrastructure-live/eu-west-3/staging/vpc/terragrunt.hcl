# --- Init --- #
include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Include the envcommon configuration for the component.
include "envcommon" {
  path = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/vpc.hcl"
  expose = true
}

inputs = {
  vpc_cidr_block = "10.1.0.0/16"
  public_subnets = ["10.1.1.0/24", "10.1.2.0/24"]
  private_eks_subnets = ["10.1.3.0/24", "10.1.4.0/24"]
  private_db_subnets = ["10.1.5.0/24", "10.1.6.0/24"]
}

terraform {
  source = "${include.envcommon.locals.base_source_url}?ref=1.0.0"
}