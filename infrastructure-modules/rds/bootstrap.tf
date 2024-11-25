resource "aws_lambda_layer_version" "psycopg2_layer" {
  layer_name          = "psycopg2-layer"
  compatible_runtimes = ["python3.8"]
  filename            = var.psycopg2_zip_file
}

resource "aws_lambda_function" "rds_db_creator" {
  filename         = var.lambda_zip_file
  function_name    = "${var.env}-bootstrap-db"
  handler          = var.lambda_handler
  runtime          = var.lambda_runtime
  layers           = [aws_lambda_layer_version.psycopg2_layer.arn]
  role             = aws_iam_role.lambda_role.arn
  timeout          = 10
  source_code_hash = filebase64sha256(var.lambda_zip_file)

  vpc_config {
    subnet_ids         = var.db_subnet_ids
    security_group_ids = [aws_security_group.lambda_sg.id]
  }

  depends_on = [aws_db_instance.main, aws_lambda_layer_version.psycopg2_layer]

  tags = {
    Name        = "${var.env}-rds-bootstrap-lambda"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_lambda_invocation" "invoke_create_db" {
  function_name = aws_lambda_function.rds_db_creator.function_name
  input = jsonencode({
    database               = "${var.env}_${var.db_name}",
    rds_credentials_secret = aws_secretsmanager_secret.rds_credentials.name
    db_host                = aws_db_instance.main.address
    region_name            = "eu-west-3"
  })
  depends_on = [aws_lambda_function.rds_db_creator, aws_lambda_layer_version.psycopg2_layer]
}

resource "aws_iam_role" "lambda_role" {
  name = "${var.env}-lambda-role-rds-access"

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

resource "aws_iam_policy" "lambda_policy" {
  name = "lambda-rds-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "rds:DescribeDBInstances",
          "rds:Connect"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action   = "logs:*"
        Effect   = "Allow"
        Resource = "*"
      },
      { Action = [
        "ec2:CreateNetworkInterface",
        "ec2:DescribeNetworkInterfaces",
        "ec2:DeleteNetworkInterface"
        ],
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "secretsmanager:GetSecretValue"
        Resource = aws_secretsmanager_secret.rds_credentials.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_attach" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

resource "aws_security_group" "lambda_sg" {
  name        = "${var.env}-bootstrap-db-lambda-sg"
  description = "Security group for Lambda to access PostgreSQL"
  vpc_id      = var.vpc_id

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
  }

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.rds_sg.id]
  }

  tags = {
    Name        = "${var.env}-rds-lambda-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
