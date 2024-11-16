resource "aws_subnet" "public_subnet" {
  count                = length(var.public_subnets)
  availability_zone_id = var.availability_zones_id[count.index]

  cidr_block              = var.public_subnets[count.index]
  vpc_id                  = aws_vpc.main.id
  map_public_ip_on_launch = false

  tags = {
    Name        = "${var.env}-public-subnet-${count.index + 1}"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_subnet" "private_subnet_eks" {
  count                = length(var.private_eks_subnets)
  availability_zone_id = var.availability_zones_id[count.index]

  cidr_block = var.private_eks_subnets[count.index]
  vpc_id     = aws_vpc.main.id

  tags = {
    Name        = "${var.env}-private-subnet-eks-${count.index + 1}"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_subnet" "private_subnet_db" {
  count                = length(var.private_db_subnets)
  availability_zone_id = var.availability_zones_id[count.index]

  cidr_block = var.private_db_subnets[count.index]
  vpc_id     = aws_vpc.main.id

  tags = {
    Name        = "${var.env}-private-subnet-db-${count.index + 1}"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
