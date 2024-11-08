# --- Init ---
include "root" {
  path = find_in_parent_folders()
}

include "env" {
  path           = find_in_parent_folders("env.hcl")
  expose         = true
  merge_strategy = "no_merge"
}

# --- Spec ---
# Lambda template : see https://github.com/aws-samples/aws-secrets-manager-rotation-lambdas
inputs = {
  env             = include.env.locals.env
  name            = "db-test-password"
  description     = "database password"
  needrotation = true
  rotation_interval = 7
  lambda_zip_file = find_in_parent_folders("assets/rotate_secret.zip")
  lambda_handler = "index.lambda_handler"
  lambda_runtime = "python3.8"
}

# --- Data ---
terraform {
  source = "../../../infrastructure-modules/secrets-manager"
}