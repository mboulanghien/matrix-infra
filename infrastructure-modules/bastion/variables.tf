variable "env" {
  description = "Environment name"
  type        = string
}

variable "ec2-bastion-public-key-path" {
  type = string
}

variable "ec2-bastion-private-key-path" {
  type = string
}

variable "authorized_ips" {
  type    = list(string)
}

variable "bastion_instance_type" {
  type    = string
  default = "t2.micro"
}

variable "vpc_id" {
  type    = string
}

variable "public_subnets_id" {
  type = list(string)
}

