data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# --- Random Password ---
resource "random_password" "generated_password" {
  length  = var.password_length
  special = true
  upper   = true
  lower   = true
  numeric = true
}

# --- Secret Manager ---
resource "aws_secretsmanager_secret" "main" {
  description             = var.description
  name                    = "${var.env}-${var.name}"
  recovery_window_in_days = var.recovery_window_in_days

  tags = {
    "environment" = var.env
    "managedBy"   = "Terragrunt"
  }
}

# --- Version ---
resource "aws_secretsmanager_secret_version" "main" {
  secret_id = aws_secretsmanager_secret.main.id
  secret_string = jsonencode({
    password = random_password.generated_password.result
  })
}

# --- Rotation ---
resource "aws_secretsmanager_secret_rotation" "main" {
  count               = var.needrotation == true ? 1 : 0
  secret_id           = aws_secretsmanager_secret.main.id
  rotation_lambda_arn = aws_lambda_function.rotation_lambda.arn

  rotation_rules {
    automatically_after_days = var.rotation_interval
  }
}


# --- Rotation Lambda ---
resource "aws_lambda_function" "rotation_lambda" {
  filename      = var.lambda_zip_file
  function_name = "${var.env}-rotation_lambda"
  role          = aws_iam_role.lambda_rotation_role.arn
  handler       = var.lambda_handler
  runtime       = var.lambda_runtime

  environment {
    variables = {
      SECRETS_MANAGER_ENDPOINT = "https://secretsmanager.${data.aws_region.current.name}.amazonaws.com"
    }
  }
}

resource "aws_lambda_permission" "allow_secretsmanager" {
  statement_id  = "AllowSecretsManagerInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.rotation_lambda.function_name
  principal     = "secretsmanager.amazonaws.com"
  source_arn    = aws_secretsmanager_secret.main.arn
}

resource "aws_iam_role" "lambda_rotation_role" {
  name = "${var.env}-custom-lambda-rotation-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_rotation_policy_attachment" {
  role       = aws_iam_role.lambda_rotation_role.name
  policy_arn = aws_iam_policy.lambda_rotation_policy.arn
}

resource "aws_iam_policy" "lambda_rotation_policy" {
  name = "${var.env}-custom-lambda-rotation-policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:PutSecretValue",
          "secretsmanager:UpdateSecretVersionStage",
          "secretsmanager:DescribeSecret"
        ]
        Resource = "arn:aws:secretsmanager:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:secret:*"
      },
      {
        Effect : "Allow",
        Action : [
          "secretsmanager:GetRandomPassword"
        ],
        Resource : "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}
