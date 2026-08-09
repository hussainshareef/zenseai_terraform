output "secret_arns" {
  description = "Map of secret names to ARNs"
  value = {
    mysql_admin      = aws_secretsmanager_secret.mysql_admin.arn
    postgresql_admin = aws_secretsmanager_secret.postgresql_admin.arn
    redis_auth       = aws_secretsmanager_secret.redis_auth.arn
    jwt_secret       = aws_secretsmanager_secret.jwt_secret.arn
    api_key          = aws_secretsmanager_secret.api_key.arn
    sonarqube_token  = aws_secretsmanager_secret.sonarqube_token.arn
    storage_access   = aws_secretsmanager_secret.storage_access.arn
  }
}

output "secrets_read_policy_arn" {
  description = "ARN of the IAM policy for reading secrets"
  value       = aws_iam_policy.secrets_read.arn
}

output "mysql_admin_secret_name" {
  description = "Name of the MySQL admin secret"
  value       = aws_secretsmanager_secret.mysql_admin.name
}

output "postgresql_admin_secret_name" {
  description = "Name of the PostgreSQL admin secret"
  value       = aws_secretsmanager_secret.postgresql_admin.name
}

output "redis_auth_secret_name" {
  description = "Name of the Redis auth secret"
  value       = aws_secretsmanager_secret.redis_auth.name
}

output "jwt_secret_name" {
  description = "Name of the JWT secret"
  value       = aws_secretsmanager_secret.jwt_secret.name
}

output "mysql_password" {
  description = "Generated MySQL admin password"
  value       = random_password.mysql_admin.result
  sensitive   = true
}

output "postgresql_password" {
  description = "Generated PostgreSQL admin password"
  value       = random_password.postgresql_admin.result
  sensitive   = true
}

output "redis_auth_token" {
  description = "Generated Redis auth token"
  value       = random_password.redis_auth_token.result
  sensitive   = true
}