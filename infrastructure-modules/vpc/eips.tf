resource "aws_eip" "main" {
  count      = length(aws_subnet.public_subnet)
  depends_on = [aws_internet_gateway.main]

  tags = {
    Name        = "${var.env}-eip-${count.index + 1}"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
