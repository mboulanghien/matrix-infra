resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = {
    Name        = "${var.env}-route-table-public"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_route_table_association" "public_association" {
  count          = length(var.public_subnet_cidr_blocks)
  subnet_id      = aws_subnet.public_subnet[count.index].id
  route_table_id = aws_route_table.public.id
}


resource "aws_route_table" "private_eks" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[count.index].id
  }
  tags = {
    Name        = "${var.env}-route-table-private-eks"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_route_table_association" "private_association_eks" {
  count          = length(var.private_subnet_eks_cidr_blocks)
  subnet_id      = aws_subnet.private_subnet_eks[count.index].id
  route_table_id = aws_route_table.private_eks.id
}

resource "aws_route_table" "private_db" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[count.index].id
  }
  tags = {
    Name        = "${var.env}-route-table-private-db"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_route_table_association" "private_association_db" {
  count          = length(var.private_subnet_db_cidr_blocks)
  subnet_id      = aws_subnet.private_subnet_eks[count.index].id
  route_table_id = aws_route_table.private_db.id
}
