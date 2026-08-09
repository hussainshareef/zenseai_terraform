output "mysql_endpoint" {
  description = "Endpoint of the RDS MySQL instance"
  value       = var.enable_rds_mysql ? aws_db_instance.mysql[0].endpoint : null
}

output "mysql_address" {
  description = "Hostname of the RDS MySQL instance"
  value       = var.enable_rds_mysql ? aws_db_instance.mysql[0].address : null
}

output "mysql_port" {
  description = "Port of the RDS MySQL instance"
  value       = var.enable_rds_mysql ? aws_db_instance.mysql[0].port : null
}

output "mysql_database_name" {
  description = "Database name of the MySQL instance"
  value       = var.enable_rds_mysql ? aws_db_instance.mysql[0].db_name : null
}

output "mysql_username" {
  description = "Master username of the MySQL instance"
  value       = var.enable_rds_mysql ? aws_db_instance.mysql[0].username : null
}

output "mysql_password" {
  description = "Master password of the MySQL instance"
  value       = var.enable_rds_mysql ? random_password.mysql_admin[0].result : null
  sensitive   = true
}

output "postgresql_endpoint" {
  description = "Endpoint of the RDS PostgreSQL instance"
  value       = var.enable_rds_postgresql ? aws_db_instance.postgresql[0].endpoint : null
}

output "postgresql_address" {
  description = "Hostname of the RDS PostgreSQL instance"
  value       = var.enable_rds_postgresql ? aws_db_instance.postgresql[0].address : null
}

output "postgresql_port" {
  description = "Port of the RDS PostgreSQL instance"
  value       = var.enable_rds_postgresql ? aws_db_instance.postgresql[0].port : null
}

output "postgresql_database_name" {
  description = "Database name of the PostgreSQL instance"
  value       = var.enable_rds_postgresql ? aws_db_instance.postgresql[0].db_name : null
}

output "postgresql_username" {
  description = "Master username of the PostgreSQL instance"
  value       = var.enable_rds_postgresql ? aws_db_instance.postgresql[0].username : null
}

output "postgresql_password" {
  description = "Master password of the PostgreSQL instance"
  value       = var.enable_rds_postgresql ? random_password.postgresql_admin[0].result : null
  sensitive   = true
}

output "db_subnet_group_name" {
  description = "Name of the DB subnet group"
  value       = aws_db_subnet_group.this.name
}