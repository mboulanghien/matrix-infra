variable "env" {
  description = "The name of the environment (e.g., 'dev', 'staging', 'prod')."
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC where the resources will be deployed."
  type        = string
}

variable "private_subnets_eks_id" {
  description = "A list of private subnet IDs where EKS cluster is deployed."
  type        = list(string)
}

variable "vpc_cidr_block" {
  description = "The CIDR block associated with the VPC (e.g., '10.0.0.0/16')."
  type        = string
}
