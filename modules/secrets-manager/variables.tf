variable "project" {
  description = "Project name"
  type        = string
}

variable "env" {
  description = "Environment name (dev, qa, prod)"
  type        = string
}

variable "common_tags" { default = {} }

variable "db_secret_name" {
  description = "Secret name to store in Secrets Manager"
  type        = string
  # sensitive   = true
}

variable "secret_values" {
  description = "Key-value pairs to store in AWS Secrets Manager"
  type        = map(string)
  sensitive   = true
}
