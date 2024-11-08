resource "aws_vpc_endpoint" "s3" {
  vpc_id       = aws_vpc.main.id
  service_name = "com.amazonaws.${var.region}.s3"
  route_table_ids = [
    aws_route_table.private_eks.id,
    aws_route_table.private_db.id
  ]

  tags = {
    Name        = "${var.env}-vpc-endpoint"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
