resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name        = "${var.env}-public-route-table"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_route_table_association" "public_association" {
  count          = length(aws_subnet.public_subnet)
  subnet_id      = aws_subnet.public_subnet[count.index].id
  route_table_id = aws_route_table.public.id
}

// Une table de routage par AZ
resource "aws_route_table" "private" {
  count  = length(var.availability_zones_id)
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[count.index].id
  }

  tags = {
    Name        = "${var.env}-private-route-table-${count.index + 1}"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

// Association de chaque subnet privé à la table de routage correspondante dans son AZ
resource "aws_route_table_association" "private_association_eks" {
  count          = length(aws_subnet.private_subnet_eks)
  subnet_id      = aws_subnet.private_subnet_eks[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

resource "aws_route_table_association" "private_association_db" {
  count          = length(aws_subnet.private_subnet_db)
  subnet_id      = aws_subnet.private_subnet_db[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}
