output "db_instance_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "db_reader_endpoint" {
  value = aws_db_instance.replica.endpoint
}

output "rds_proxy_endpoint" {
  value = aws_db_proxy.main.endpoint
}
