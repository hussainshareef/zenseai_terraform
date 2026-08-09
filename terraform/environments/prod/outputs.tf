output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.cluster.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.cluster.cluster_endpoint
  sensitive   = true
}

output "kubeconfig_command" {
  description = "kubeconfig retrieval command"
  value       = "aws eks update-kubeconfig --region ap-south-1 --name ${module.cluster.cluster_name}"
}

output "ecr_repository_urls" {
  description = "ECR repository URLs"
  value       = module.registry.repository_urls
}

output "rds_mysql_endpoint" {
  description = "RDS MySQL endpoint"
  value       = module.database.mysql_endpoint
  sensitive   = true
}

output "rds_postgresql_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = module.database.postgresql_endpoint
  sensitive   = true
}

output "redis_endpoint" {
  description = "Redis endpoint"
  value       = module.cache.redis_endpoint
  sensitive   = true
}

output "s3_bucket_names" {
  description = "S3 bucket names"
  value       = module.storage.bucket_names
}

output "secret_arns" {
  description = "Secret ARNs"
  value       = module.secrets.secret_arns
  sensitive   = true
}

output "environment" {
  description = "Environment name"
  value       = var.environment
}

output "app_url" {
  description = "Application URL"
  value       = module.ingress.app_url
}

output "alb_arn" {
  description = "ALB ARN"
  value       = module.ingress.alb_arn
}