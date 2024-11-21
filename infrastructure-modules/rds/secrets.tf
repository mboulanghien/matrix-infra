# --- Random Password ---
resource "random_password" "generated_password" {
  length  = var.password_length
  special = true
  upper   = true
  lower   = true
  numeric = true
}

# --- Secret Manager RDS Credentials ---
resource "aws_secretsmanager_secret" "rds_credentials" {
  description             = var.description_rds_credentials
  name                    = "${var.env}/rds-credentials"

  tags = {
    Name        = "${var.env}-rds-credentials"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

# --- Version RDS Credentials---
resource "aws_secretsmanager_secret_version" "rds_credentials" {
  secret_id = aws_secretsmanager_secret.rds_credentials.id
  secret_string = jsonencode({
    password = random_password.generated_password.result
    master_username             = var.master_username
  })
}

# --- Secret Manager RDS Proxy ---
resource "aws_secretsmanager_secret" "rds_proxy" {
  description             = var.description_rds_proxy
  name                    = "${var.env}/rds-proxy-endpoint"

  tags = {
    Name        = "${var.env}-rds-proxy-endpoint"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

# --- Version RDS Proxy ---
resource "aws_secretsmanager_secret_version" "rds_proxy" {
  secret_id = aws_secretsmanager_secret.rds_proxy.id
  secret_string = jsonencode({
    endpoint = aws_db_proxy.main.endpoint
  })
}


