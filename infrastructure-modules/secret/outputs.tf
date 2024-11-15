output "secret_arn" {
  description = "Secret arn"
  value       = aws_secretsmanager_secret.main.arn
}

output "secret_id" {
  description = "Secret ID"
  value       = aws_secretsmanager_secret.main.id
}

output "secret_name" {
  description = "Secret name"
  value       = aws_secretsmanager_secret.main.name
}
