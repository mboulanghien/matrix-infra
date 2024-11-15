data "aws_secretsmanager_secret" "aurora_secret" {
  name = aws_rds_cluster.main.master_user_secret[0].secret_arn
}

resource "aws_db_proxy" "main" {
  name                   = "${var.env}-aurora-rds-proxy"
  engine_family          = "POSTGRESQL"
  role_arn               = aws_iam_role.aurora_proxy_role.arn
  vpc_security_group_ids = [aws_security_group.aurora_proxy_sg.id]
  vpc_subnet_ids         = var.db_subnet_ids
  require_tls            = false

  auth {
    auth_scheme = "SECRETS"
    iam_auth    = "DISABLED"
    secret_arn  = data.aws_secretsmanager_secret.aurora_secret.arn
  }

  tags = {
    Name        = "${var.env}-aurora-rds-proxy"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_db_proxy_default_target_group" "main" {
  db_proxy_name = aws_db_proxy.main.name

  connection_pool_config {
    connection_borrow_timeout    = 120
    max_connections_percent      = 100
    max_idle_connections_percent = 50
  }
}

resource "aws_db_proxy_target" "main" {
  db_cluster_identifier = aws_rds_cluster.main.id
  db_proxy_name         = aws_db_proxy.main.name
  target_group_name     = aws_db_proxy_default_target_group.main.name
}

resource "aws_iam_role" "aurora_proxy_role" {
  name = "${var.env}-aurora-proxy-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "rds.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = ""
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "rds_proxy_secrets" {
  role       = aws_iam_role.aurora_proxy_role.name
  policy_arn = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
}
