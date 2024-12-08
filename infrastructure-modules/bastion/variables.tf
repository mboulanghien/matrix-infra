variable "env" {
  description = "The name of the environment (e.g., 'dev', 'staging', 'prod')."
  type        = string
}

variable "ssm_instance_type" {
  type    = string
  default = "t2.micro"
}

variable "vpc_id" {
  description = "The ID of the VPC where the resources will be deployed."
  type        = string
}

variable "public_subnets_id" {
  type = list(string)
}

