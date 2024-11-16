resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr_block

  # Needed for eks
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.env}-vpc"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
