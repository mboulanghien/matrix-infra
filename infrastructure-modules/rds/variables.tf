variable "env" {
  description = "Environment name"
  type        = string
}

variable "availability_zones" {
  description = "Availability zones ids"
  type        = list(string)
}

# -- Cluster --
variable "vpc_id" {
  type    = string
  default = ""
}

variable "db_name" {
  type    = string
  default = "rds-db"
}

variable "master_username" {
  type    = string
  default = "postgres"
}

variable "instance_class" {
  type    = string
  default = "db.t3.small"
}

variable "deletion_protection" {
  type    = bool
  default = false
}

variable "backup_retention_period" {
  type    = number
  default = 7
}

# -- DB Subnet Group
variable "subnet_group_name" {
  type    = string
  default = "aurora-subnet-group"
}

variable "db_subnet_ids" {
  type    = list(string)
  default = []
}

variable "password_length" {
  description = "Password length"
  type        = number
  default     = 20
}
