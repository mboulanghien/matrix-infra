data "aws_secretsmanager_secret" "twingate_token" {
  name = var.twingate_api_token
}

data "aws_secretsmanager_secret_version" "twingate_token_version" {
  secret_id = data.aws_secretsmanager_secret.twingate_token.id
}

provider "twingate" {
  api_token = jsondecode(data.aws_secretsmanager_secret_version.twingate_token_version.secret_string)["TWINGATE_API_TOKEN"]
  network   = var.twingate_network
}

data "twingate_remote_network" "main" {
  name = "${var.env}-${var.twingate_remote_network}"
}

resource "twingate_connector" "aws_connector" {
  remote_network_id = data.twingate_remote_network.main.id
}

resource "twingate_connector_tokens" "aws_connector_tokens" {
  connector_id = twingate_connector.aws_connector.id
}

resource "aws_secretsmanager_secret" "twingate_connector_tokens" {
  description             = "Twingate connector tokens"
  name                    = "${var.env}/twingate/connector-tokens"
  recovery_window_in_days = 0

  tags = {
    Name        = "${var.env}-twingate-connector-tokens"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_secretsmanager_secret_version" "twingate_connector_tokens" {
  secret_id = aws_secretsmanager_secret.twingate_connector_tokens.id
  secret_string = jsonencode({
    TWINGATE_ACCESS_TOKEN  = twingate_connector_tokens.aws_connector_tokens.access_token
    TWINGATE_REFRESH_TOKEN = twingate_connector_tokens.aws_connector_tokens.refresh_token
  })
}
