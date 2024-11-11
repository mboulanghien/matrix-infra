resource "aws_vpc_endpoint" "main" {
  vpc_id       = aws_vpc.main.id
  service_name = "com.amazonaws.${var.region}.s3"

  route_table_ids = [for rt in aws_route_table.private : rt.id]

  tags = {
    Name        = "${var.env}-vpc-endpoint"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
