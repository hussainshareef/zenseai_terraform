locals {
  prefix = "${var.project_name}-${var.environment}"
}

#--------------------------------------------------------------
# ElastiCache Subnet Group
#--------------------------------------------------------------
resource "aws_elasticache_subnet_group" "this" {
  name        = "${local.prefix}-cache-subnet-group"
  description = "ElastiCache subnet group for ${var.environment}"
  subnet_ids  = var.private_subnet_ids

  tags = merge(var.tags, {
    Name        = "${local.prefix}-cache-subnet-group"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# ElastiCache Parameter Group
#--------------------------------------------------------------
resource "aws_elasticache_parameter_group" "redis" {
  name        = "${local.prefix}-redis-params"
  family      = "redis7"
  description = "Parameter group for ${var.environment} Redis"

  parameter {
    name  = "timeout"
    value = "300"
  }

  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru"
  }

  tags = merge(var.tags, {
    Name        = "${local.prefix}-redis-params"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# ElastiCache Redis Cluster
#--------------------------------------------------------------
resource "aws_elasticache_replication_group" "redis" {
  replication_group_id = "${local.prefix}-redis"
  description          = "Redis replication group for ${var.environment}"
  engine               = "redis"
  engine_version       = var.redis_engine_version
  node_type            = var.redis_node_type
  num_cache_clusters   = var.redis_num_cache_nodes
  parameter_group_name = aws_elasticache_parameter_group.redis.name
  subnet_group_name    = aws_elasticache_subnet_group.this.name
  security_group_ids   = [var.cache_security_group_id]
  port                 = var.redis_port

  auth_token = random_password.redis_auth_token.result

  # Encryption at rest and in transit
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true

  # Automatic backup
  snapshot_retention_limit = var.snapshot_retention_limit
  snapshot_window          = "02:00-03:00"
  maintenance_window       = "sun:04:00-sun:05:00"

  auto_minor_version_upgrade = true

  tags = merge(var.tags, {
    Name        = "${local.prefix}-redis"
    Environment = var.environment
  })
}

resource "random_password" "redis_auth_token" {
  length  = 32
  special = false
}