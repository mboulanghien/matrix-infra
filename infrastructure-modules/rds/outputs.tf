output "db_cluster_endpoint" {
  value = aws_rds_cluster.main.endpoint
}

output "db_reader_endpoint" {
  value = aws_rds_cluster.main.reader_endpoint
}

output "rds_proxy_endpoint" {
  value = aws_db_proxy.main.endpoint
}
