include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Include the envcommon configuration for the component.
include "envcommon" {
  path = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/rds.hcl"
  expose = true
}

inputs = {
  create_replica = false
  instance_class = "db.t4g.micro"
}

terraform {
  source = "${include.envcommon.locals.base_source_url}?ref=1.2.0"
}