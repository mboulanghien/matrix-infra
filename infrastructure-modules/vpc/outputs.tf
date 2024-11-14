// Output extra-module needed
output "vpc_id" {
  value = aws_vpc.main.id
}

output "db_subnet_ids" {
  value = [for subnet in aws_subnet.private_subnet_db : subnet.id]
}

