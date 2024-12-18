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
  flux_git_repository_url="ssh://git@gitlab.com/matrix7742243/matrix-platform.git"
  flux_cluster_path = "clusters/production"
  flux_dk_gitlab_project="matrix7742243/matrix-platform"
  desired_size = 2
  instance_types = ["t3a.large"]
  capacity_type = "SPOT"
}

terraform {
  source = "${include.envcommon.locals.base_source_url}?ref=1.1.0"
}