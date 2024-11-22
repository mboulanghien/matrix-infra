resource "aws_db_proxy" "main" {
  name                   = "${var.env}-rds-proxy"
  engine_family          = "POSTGRESQL"
  role_arn               = aws_iam_role.rds_proxy_role.arn
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  vpc_subnet_ids         = var.db_subnet_ids
  require_tls            = false

  auth {
    auth_scheme = "SECRETS"
    iam_auth    = "DISABLED"
    secret_arn  = aws_secretsmanager_secret.rds_credentials.arn
  }

  depends_on = [aws_secretsmanager_secret.rds_credentials]

  tags = {
    Name        = "${var.env}-rds-proxy"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

# resource "aws_db_proxy_default_target_group" "main" {
#   db_proxy_name = aws_db_proxy.main.name

#   connection_pool_config {
#     connection_borrow_timeout    = 120
#     max_connections_percent      = 100
#     max_idle_connections_percent = 50
#   }
# }

# resource "aws_db_proxy_target" "main" {
#   db_instance_identifier = aws_db_instance.main.identifier
#   db_proxy_name          = aws_db_proxy.main.name
#   target_group_name      = aws_db_proxy_default_target_group.main.name
# }
