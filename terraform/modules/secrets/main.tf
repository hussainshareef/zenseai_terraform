locals {
  prefix = "${var.project_name}-${var.environment}"
}

# Random passwords for auto-generated secrets
resource "random_password" "mysql_admin" {
  length  = 24
  special = false
}

resource "random_password" "postgresql_admin" {
  length  = 24
  special = false
}

resource "random_password" "redis_auth_token" {
  length  = 32
  special = false
}

resource "random_password" "jwt_secret" {
  length  = 64
  special = true
}

resource "random_password" "api_key" {
  length  = 48
  special = false
}

resource "random_password" "sonarqube_token" {
  length  = 32
  special = false
}

#--------------------------------------------------------------
# AWS Secrets Manager Secrets
#--------------------------------------------------------------
resource "aws_secretsmanager_secret" "mysql_admin" {
  name                    = "${local.prefix}-mysql-admin"
  description             = "MySQL admin credentials for ${var.environment}"
  recovery_window_in_days = 7

  tags = merge(var.tags, {
    Name        = "${local.prefix}-mysql-admin"
    Environment = var.environment
  })
}

resource "aws_secretsmanager_secret_version" "mysql_admin" {
  secret_id = aws_secretsmanager_secret.mysql_admin.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.mysql_admin.result
    host     = "" # Populated by the database module
    port     = 3306
    engine   = "mysql"
  })
}

resource "aws_secretsmanager_secret" "postgresql_admin" {
  name                    = "${local.prefix}-postgresql-admin"
  description             = "PostgreSQL admin credentials for SonarQube"
  recovery_window_in_days = 7

  tags = merge(var.tags, {
    Name        = "${local.prefix}-postgresql-admin"
    Environment = var.environment
  })
}

resource "aws_secretsmanager_secret_version" "postgresql_admin" {
  secret_id = aws_secretsmanager_secret.postgresql_admin.id
  secret_string = jsonencode({
    username = "sonaradmin"
    password = random_password.postgresql_admin.result
    host     = "" # Populated by the database module
    port     = 5432
    engine   = "postgres"
    dbname   = "sonarqube"
  })
}

resource "aws_secretsmanager_secret" "redis_auth" {
  name                    = "${local.prefix}-redis-auth"
  description             = "Redis auth token for ${var.environment}"
  recovery_window_in_days = 7

  tags = merge(var.tags, {
    Name        = "${local.prefix}-redis-auth"
    Environment = var.environment
  })
}

resource "aws_secretsmanager_secret_version" "redis_auth" {
  secret_id = aws_secretsmanager_secret.redis_auth.id
  secret_string = jsonencode({
    auth_token = random_password.redis_auth_token.result
    host       = "" # Populated by the cache module
    port       = 6379
  })
}

resource "aws_secretsmanager_secret" "jwt_secret" {
  name                    = "${local.prefix}-jwt-secret"
  description             = "JWT signing secret for ${var.environment}"
  recovery_window_in_days = 7

  tags = merge(var.tags, {
    Name        = "${local.prefix}-jwt-secret"
    Environment = var.environment
  })
}

resource "aws_secretsmanager_secret_version" "jwt_secret" {
  secret_id = aws_secretsmanager_secret.jwt_secret.id
  secret_string = jsonencode({
    jwt_secret = random_password.jwt_secret.result
  })
}

resource "aws_secretsmanager_secret" "api_key" {
  name                    = "${local.prefix}-api-key"
  description             = "API key for internal service-to-service auth"
  recovery_window_in_days = 7

  tags = merge(var.tags, {
    Name        = "${local.prefix}-api-key"
    Environment = var.environment
  })
}

resource "aws_secretsmanager_secret_version" "api_key" {
  secret_id = aws_secretsmanager_secret.api_key.id
  secret_string = jsonencode({
    api_key = random_password.api_key.result
  })
}

resource "aws_secretsmanager_secret" "sonarqube_token" {
  name                    = "${local.prefix}-sonarqube-token"
  description             = "SonarQube admin token for ${var.environment}"
  recovery_window_in_days = 7

  tags = merge(var.tags, {
    Name        = "${local.prefix}-sonarqube-token"
    Environment = var.environment
  })
}

resource "aws_secretsmanager_secret_version" "sonarqube_token" {
  secret_id = aws_secretsmanager_secret.sonarqube_token.id
  secret_string = jsonencode({
    token = random_password.sonarqube_token.result
  })
}

# Storage access keys secret
resource "aws_secretsmanager_secret" "storage_access" {
  name                    = "${local.prefix}-storage-access"
  description             = "S3 storage access configuration for ${var.environment}"
  recovery_window_in_days = 7

  tags = merge(var.tags, {
    Name        = "${local.prefix}-storage-access"
    Environment = var.environment
  })
}

resource "aws_secretsmanager_secret_version" "storage_access" {
  secret_id = aws_secretsmanager_secret.storage_access.id
  secret_string = jsonencode({
    uploads_bucket      = "${local.prefix}-uploads"
    artifacts_bucket    = "${local.prefix}-artifacts"
    transactions_bucket = "${local.prefix}-transactions"
    logs_bucket         = "${local.prefix}-logs"
  })
}

#--------------------------------------------------------------
# IAM Policy for EKS Cluster to Read Secrets
#--------------------------------------------------------------
resource "aws_iam_policy" "secrets_read" {
  name        = "${local.prefix}-secrets-read-policy"
  description = "Allow reading secrets from Secrets Manager for ${var.environment}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret",
          "secretsmanager:ListSecrets"
        ]
        Resource = [
          aws_secretsmanager_secret.mysql_admin.arn,
          aws_secretsmanager_secret.postgresql_admin.arn,
          aws_secretsmanager_secret.redis_auth.arn,
          aws_secretsmanager_secret.jwt_secret.arn,
          aws_secretsmanager_secret.api_key.arn,
          aws_secretsmanager_secret.sonarqube_token.arn,
          aws_secretsmanager_secret.storage_access.arn,
        ]
      },
    ]
  })

  tags = merge(var.tags, {
    Name        = "${local.prefix}-secrets-read-policy"
    Environment = var.environment
  })
}