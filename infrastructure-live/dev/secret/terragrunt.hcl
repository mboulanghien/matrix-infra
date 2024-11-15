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

# --- Aurora Secret ---
# inputs = {
#   env             = include.env.locals.env
#   name            = "aurora-admin-secret"
#   description     = "Aurora cluster admin password"
#   needrotation = false
#   lambda_zip_file = find_in_parent_folders("assets/rotate_secret.zip")
#   lambda_handler = "index.lambda_handler"
#   lambda_runtime = "python3.8"
# }

# terraform {
#   source = "../../../infrastructure-modules/secrets-manager"
# }

# --- Next Secret ---
