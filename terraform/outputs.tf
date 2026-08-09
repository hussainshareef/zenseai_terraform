output "vpc_id" {
  description = "ID of the created VPC"
  value       = try(module.network[0].vpc_id, null)
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = try(module.network[0].private_subnet_ids, null)
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = try(module.network[0].public_subnet_ids, null)
}

output "cluster_name" {
  description = "Name of the EKS cluster"
  value       = try(module.cluster[0].cluster_name, null)
}

output "cluster_endpoint" {
  description = "Endpoint for the EKS cluster API server"
  value       = try(module.cluster[0].cluster_endpoint, null)
  sensitive   = true
}

output "cluster_certificate_authority" {
  description = "Base64-encoded certificate data for the EKS cluster"
  value       = try(module.cluster[0].cluster_certificate_authority, null)
  sensitive   = true
}

output "cluster_oidc_arn" {
  description = "ARN of the EKS cluster OIDC provider"
  value       = try(module.cluster[0].cluster_oidc_arn, null)
}

output "cluster_oidc_url" {
  description = "URL of the EKS cluster OIDC provider"
  value       = try(module.cluster[0].cluster_oidc_url, null)
}

output "kubeconfig_command" {
  description = "Command to retrieve kubeconfig for the EKS cluster"
  value       = try("aws eks update-kubeconfig --region ${var.aws_region} --name ${module.cluster[0].cluster_name}", null)
}

output "ecr_repository_urls" {
  description = "Map of ECR repository names to URLs"
  value       = try(module.registry[0].repository_urls, null)
}

output "rds_mysql_endpoint" {
  description = "Endpoint of the RDS MySQL instance"
  value       = try(module.database[0].mysql_endpoint, null)
  sensitive   = true
}

output "rds_postgresql_endpoint" {
  description = "Endpoint of the RDS PostgreSQL instance"
  value       = try(module.database[0].postgresql_endpoint, null)
  sensitive   = true
}

output "redis_endpoint" {
  description = "Endpoint of the ElastiCache Redis cluster"
  value       = try(module.cache[0].redis_endpoint, null)
  sensitive   = true
}

output "s3_bucket_names" {
  description = "Map of S3 bucket names"
  value       = try(module.storage[0].bucket_names, null)
}

output "secret_manager_arns" {
  description = "Map of Secrets Manager secret ARNs"
  value       = try(module.secrets[0].secret_arns, null)
  sensitive   = true
}

output "ingress_alb_arn" {
  description = "ARN of the ALB for ingress"
  value       = try(module.ingress[0].alb_arn, null)
}

output "acm_certificate_arn" {
  description = "ARN of the ACM certificate"
  value       = try(module.ingress[0].acm_certificate_arn, null)
}

output "route53_zone_id" {
  description = "ID of the Route53 hosted zone"
  value       = try(module.ingress[0].route53_zone_id, null)
}

output "cloudwatch_log_groups" {
  description = "Map of CloudWatch log group names"
  value       = try(module.observability[0].log_group_names, null)
}

output "environment" {
  description = "Current environment name"
  value       = var.environment
}

output "region" {
  description = "AWS region"
  value       = var.aws_region
}

# ── Status outputs ──────────────────────────────────────────────────────────
output "module_status" {
  description = "Status of each module (enabled/disabled)"
  value = {
    network        = var.enable_network
    secrets        = var.enable_secrets_manager
    registry       = var.enable_registry
    cluster        = var.enable_eks_cluster
    database       = var.enable_rds_mysql || var.enable_rds_postgresql
    cache          = var.enable_elasticache_redis
    storage        = var.enable_s3_storage
    ingress        = var.enable_ingress
    observability  = var.enable_observability
  }
}