# --- Init --- #
include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Include the envcommon configuration for the component.
include "envcommon" {
  path = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/eks.hcl"
  expose = true
}

inputs = {
  flux_cluster_path = "clusters/staging"
  desired_size = 2
  instance_types = ["t3a.large"]
  capacity_type = "SPOT"
}

terraform {
  source = "${include.envcommon.locals.base_source_url}?ref=1.0.1"
}