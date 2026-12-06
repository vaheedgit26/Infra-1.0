resource "aws_secretsmanager_secret" "secret" {
  name                    = var.secret_name
  description             = "Database credentials for the ${var.project}-${var.env} environment"
  recovery_window_in_days = 0

  tags = merge (
    var.common_tags,
    { 
      Name = var.db_secret_name
    }
  )
}

resource "aws_secretsmanager_secret_version" "secret_version" {
  secret_id = aws_secretsmanager_secret.secret.id
  secret_string = jsonencode(var.secret_values)
}
