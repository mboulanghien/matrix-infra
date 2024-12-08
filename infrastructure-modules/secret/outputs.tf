output "secret_arn" {
  description = "The ARN (Amazon Resource Name) of the created secret in AWS Secrets Manager."
  value       = aws_secretsmanager_secret.main.arn
}

output "secret_id" {
  description = "The ID of the created secret in AWS Secrets Manager."
  value       = aws_secretsmanager_secret.main.id
}

output "secret_name" {
  description = "The name of the created secret in AWS Secrets Manager."
  value       = aws_secretsmanager_secret.main.name
}
