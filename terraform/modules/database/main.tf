locals {
  prefix = "${var.project_name}-${var.environment}"
}

#--------------------------------------------------------------
# DB Subnet Group
#--------------------------------------------------------------
resource "aws_db_subnet_group" "this" {
  name        = "${local.prefix}-db-subnet-group"
  description = "Database subnet group for ${var.environment}"
  subnet_ids  = var.private_subnet_ids

  tags = merge(var.tags, {
    Name        = "${local.prefix}-db-subnet-group"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# RDS MySQL Instance
#--------------------------------------------------------------
resource "aws_db_instance" "mysql" {
  count = var.enable_rds_mysql ? 1 : 0

  identifier = "${local.prefix}-mysql"

  engine         = "mysql"
  engine_version = "8.0"
  instance_class = var.rds_instance_class

  allocated_storage     = var.rds_allocated_storage
  max_allocated_storage = var.mysql_storage_max
  storage_encrypted     = true
  storage_type          = "gp3"

  db_name  = "aieb"
  username = "admin"
  password = random_password.mysql_admin[0].result
  port     = 3306

  multi_az               = var.rds_multi_az
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.database_security_group_id]

  backup_retention_period = var.backup_retention_period
  backup_window           = var.preferred_backup_window
  maintenance_window      = var.preferred_maintenance_window

  copy_tags_to_snapshot = true
  skip_final_snapshot   = var.environment != "prod"
  deletion_protection   = var.environment == "prod"

  auto_minor_version_upgrade = true

  parameter_group_name = aws_db_parameter_group.mysql[0].name

  tags = merge(var.tags, {
    Name        = "${local.prefix}-mysql"
    Environment = var.environment
  })
}

resource "random_password" "mysql_admin" {
  count   = var.enable_rds_mysql ? 1 : 0
  length  = 24
  special = false
}

resource "aws_db_parameter_group" "mysql" {
  count = var.enable_rds_mysql ? 1 : 0

  name        = "${local.prefix}-mysql-params"
  family      = "mysql8.0"
  description = "Parameter group for ${var.environment} MySQL"

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  parameter {
    name  = "collation_server"
    value = "utf8mb4_unicode_ci"
  }

  tags = merge(var.tags, {
    Name        = "${local.prefix}-mysql-params"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# RDS PostgreSQL Instance (for SonarQube)
#--------------------------------------------------------------
resource "aws_db_instance" "postgresql" {
  count = var.enable_rds_postgresql ? 1 : 0

  identifier = "${local.prefix}-postgresql"

  engine         = "postgres"
  engine_version = "16.3"
  instance_class = var.rds_instance_class

  allocated_storage     = var.rds_allocated_storage
  max_allocated_storage = var.postgresql_storage_max
  storage_encrypted     = true
  storage_type          = "gp3"

  db_name  = "sonarqube"
  username = "sonaradmin"
  password = random_password.postgresql_admin[0].result
  port     = 5432

  multi_az               = var.rds_multi_az
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.database_security_group_id]

  backup_retention_period = var.backup_retention_period
  backup_window           = var.preferred_backup_window
  maintenance_window      = var.preferred_maintenance_window

  copy_tags_to_snapshot = true
  skip_final_snapshot   = var.environment != "prod"
  deletion_protection   = var.environment == "prod"

  auto_minor_version_upgrade = true

  parameter_group_name = aws_db_parameter_group.postgresql[0].name

  tags = merge(var.tags, {
    Name        = "${local.prefix}-postgresql"
    Environment = var.environment
  })
}

resource "random_password" "postgresql_admin" {
  count   = var.enable_rds_postgresql ? 1 : 0
  length  = 24
  special = false
}

resource "aws_db_parameter_group" "postgresql" {
  count = var.enable_rds_postgresql ? 1 : 0

  name        = "${local.prefix}-postgresql-params"
  family      = "postgres16"
  description = "Parameter group for ${var.environment} PostgreSQL"

  parameter {
    name  = "max_connections"
    value = "200"
  }

  tags = merge(var.tags, {
    Name        = "${local.prefix}-postgresql-params"
    Environment = var.environment
  })
}