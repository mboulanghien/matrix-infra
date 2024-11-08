output "secret_arn" {
  description = "Secret arn"
  value       = aws_secretsmanager_secret.this.arn
}

output "secret_id" {
  description = "Secret ID"
  value       = aws_secretsmanager_secret.this.id
}
