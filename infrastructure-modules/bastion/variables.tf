variable "env" {
  description = "Environment name"
  type        = string
}

variable "ssm_instance_type" {
  type    = string
  default = "t2.micro"
}

variable "vpc_id" {
  type = string
}

variable "public_subnets_id" {
  type = list(string)
}

