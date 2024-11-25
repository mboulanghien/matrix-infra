variable "env" {
  description = "Environment name"
  type        = string
}

variable "availability_zones" {
  description = "Availability zones ids"
  type        = list(string)
}

variable "vpc_id" {
  type = string
}

variable "private_subnets_eks_id" {
  description = "Set of eks subnets ids."
  type        = list(string)
}

variable "vpc_cidr_block" {
  description = "CIDR (Classless Inter-Domain Routing)"
  type        = string
}
