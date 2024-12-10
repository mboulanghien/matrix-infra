include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Include the envcommon configuration for the component.
include "envcommon" {
  path = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/bastion.hcl"
  expose = true
}

terraform {
  source = "../../../../infrastructure-modules/bastion/"
}