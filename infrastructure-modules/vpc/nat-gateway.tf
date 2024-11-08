resource "aws_eip" "main" {
  count = length(var.public_subnet_cidr_blocks)
  vpc   = true
}

resource "aws_nat_gateway" "" {
  count         = length(var.public_subnet_cidr_blocks)
  allocation_id = aws_eip.main[count.index].id
  subnet_id     = aws_subnet.public_subnet[count.index].id

  tags = {
    Name        = "${var.env}-nat-gateway-${count.index + 1}"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
