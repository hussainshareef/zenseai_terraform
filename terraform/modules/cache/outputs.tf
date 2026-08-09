output "redis_endpoint" {
  description = "Endpoint (primary endpoint) of the ElastiCache Redis replication group"
  value       = aws_elasticache_replication_group.redis.primary_endpoint_address
}

output "redis_port" {
  description = "Port of the ElastiCache Redis replication group"
  value       = aws_elasticache_replication_group.redis.port
}

output "redis_id" {
  description = "ID of the ElastiCache Redis replication group"
  value       = aws_elasticache_replication_group.redis.id
}

output "redis_auth_token" {
  description = "Auth token for Redis"
  value       = random_password.redis_auth_token.result
  sensitive   = true
}

output "redis_parameter_group_name" {
  description = "Name of the Redis parameter group"
  value       = aws_elasticache_parameter_group.redis.name
}