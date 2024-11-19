variable "env" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  type    = string
}

variable "desired_size" {
  description = "Desired number of worker nodes in private subnet"
  default = 1
  type = number
}

variable "max_size" {
  description = "Maximum number of worker nodes in private subnet."
  default = 2
  type = number
}

variable "min_size" {
  description = "Minimum number of worker nodes in private subnet."
  default = 1
  type = number
}

variable "instance_types" {
  type = list(string)
  default = ["t2.micro"]
  description = "Set of instance types associated with the EKS Node Group."
}

variable "private_subnets_eks_id" {
  type = list(string)
}

variable "vpc_cidr_block" {
  description = "CIDR (Classless Inter-Domain Routing)"
  type        = list(string)
}