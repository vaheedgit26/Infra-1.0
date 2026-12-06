output "aws_secret_name" {
  description = "Name of the secret created"
  value       = aws_secretsmanager_secret.secret.name
}

output "aws_secret_arn" {
  description = "ARN of the secret created"
  value       = aws_secretsmanager_secret.secret.arn
}
