resource "aws_subnet" "public_subnet" {
  count                   = length(var.public_subnet_cidr_blocks)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = element(var.public_subnet_cidr_blocks, count.index)
  availability_zone       = element(var.availability_zones, count.index)
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.env}-public-subnet-${count.index + 1}"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_subnet" "private_subnet_eks" {
  count             = length(var.private_subnet_eks_cidr_blocks)
  vpc_id            = aws_vpc.main.id
  cidr_block        = element(var.private_subnet_eks_cidr_blocks, count.index)
  availability_zone = element(var.availability_zones, count.index)

  tags = {
    Name        = "${var.env}-private-subnet-eks-${count.index + 1}"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_subnet" "private_subnet_db" {
  count             = length(var.private_subnet_db_cidr_blocks)
  vpc_id            = aws_vpc.main.id
  cidr_block        = element(var.private_subnet_db_cidr_blocks, count.index)
  availability_zone = element(var.availability_zones, count.index)

  tags = {
    Name        = "${var.env}-private-subnet-db-${count.index + 1}"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

