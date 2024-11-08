variable "env" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "aws region to deploy to"
  type        = string
  default     = "eu-central-1"
}

variable "vpc_cidr_block" {
  description = "CIDR (Classless Inter-Domain Routing)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr_blocks" {
  description = "CIDR block range for the public subnet"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_eks_cidr_blocks" {
  description = "CIDR block range for the private subnet eks"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "private_subnet_db_cidr_blocks" {
  description = "CIDR block range for the private subnet db"
  type        = list(string)
  default     = ["10.0.5.0/24", "10.0.6.0/24"]
}

variable "availability_zones" {
  description = "List of availability zones for the selected region"
  type        = list(string)
  default     = ["eu-central-1a", "eu-central-1b"]
}
