variable "env" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "eks_version" {
  description = "EKS version"
  default     = "1.31"
  type        = string
}

variable "desired_size" {
  description = "Desired number of worker nodes in private subnet"
  default     = 2
  type        = number
}

variable "max_size" {
  description = "Maximum number of worker nodes in private subnet."
  default     = 4
  type        = number
}

variable "min_size" {
  description = "Minimum number of worker nodes in private subnet."
  default     = 2
  type        = number
}

variable "capacity_type" {
  description = "Type of capacity associated with the EKS Node Group"
  default     = "ON_DEMAND"
  type        = string
}

variable "instance_types" {
  type        = list(string)
  default     = ["t2.micro"]
  description = "Set of instance types associated with the EKS Node Group."
}

variable "private_subnets_eks_id" {
  type = list(string)
}

variable "vpc_cidr_block" {
  description = "CIDR (Classless Inter-Domain Routing)"
  type        = list(string)
}
