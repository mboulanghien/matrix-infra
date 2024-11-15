// Output extra-module needed
output "vpc_id" {
  value = aws_vpc.main.id
}

output "db_subnet_ids" {
  value = aws_subnet.private_subnet_db[*].id
}

