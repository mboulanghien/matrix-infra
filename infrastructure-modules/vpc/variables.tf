variable "env" {
  description = "The name of the environment (e.g., 'dev', 'staging', 'prod')."
  type        = string
}

variable "region" {
  description = "The AWS region where the infrastructure will be deployed (e.g. 'eu-west-1')."
  type        = string
}

variable "availability_zones_id" {
  description = "A list of availability zone IDs where resources will be created."
  type        = list(string)
}

variable "vpc_cidr_block" {
  description = "The CIDR block associated with the VPC (e.g., '10.0.0.0/16')."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "A list of CIDR blocks for the public subnets in the VPC. These subnets are accessible from the internet."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_eks_subnets" {
  description = "A list of CIDR blocks for the private subnets designated for the EKS cluster. These subnets are isolated and used for Kubernetes worker nodes."
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "private_db_subnets" {
  description = "A list of CIDR blocks for the private subnets designated for database instances."
  type        = list(string)
  default     = ["10.0.5.0/24", "10.0.6.0/24"]
}
