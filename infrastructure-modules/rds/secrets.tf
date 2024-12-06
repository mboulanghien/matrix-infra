resource "random_password" "generated_password" {
  length  = var.password_length
  special = false
  upper   = true
  lower   = true
  numeric = true
}

resource "aws_secretsmanager_secret" "rds_credentials" {
  description             = "RDS Database credentials"
  name                    = "${var.env}/rds-credentials"
  recovery_window_in_days = 0

  tags = {
    Name        = "${var.env}-rds-credentials"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

# Mandatory keys : https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/rds-proxy-secrets-arns.html
# Ici, le secret est créé pour pouvoir être utilisé par les services externes devant se connecter au DB cluster
resource "aws_secretsmanager_secret_version" "rds_credentials" {
  secret_id = aws_secretsmanager_secret.rds_credentials.id
  secret_string = jsonencode({
    username = var.master_username
    password = random_password.generated_password.result
    database = "${var.env}_${var.db_name}"
  })
}

resource "aws_secretsmanager_secret" "rds_instance_endpoint" {
  description             = "RDS Database endpoint"
  name                    = "${var.env}/rds-endpoint"
  recovery_window_in_days = 0

  tags = {
    Name        = "${var.env}-rds-endpoint"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_secretsmanager_secret_version" "rds_instance_endpoint" {
  secret_id = aws_secretsmanager_secret.rds_instance_endpoint.id
  secret_string = jsonencode({
    endpoint = aws_db_instance.main.address
  })
}
