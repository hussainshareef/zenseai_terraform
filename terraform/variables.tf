variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "ap-south-1"
}

variable "environment" {
  description = "Environment name (dev, qa, prod)"
  type        = string
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "ai-engineering-buddy"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones to use"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.30"
}

variable "node_instance_types" {
  description = "EC2 instance types for EKS node groups"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_group_min_size" {
  description = "Minimum size of the EKS node group"
  type        = number
  default     = 1
}

variable "node_group_max_size" {
  description = "Maximum size of the EKS node group"
  type        = number
  default     = 5
}

variable "node_group_desired_size" {
  description = "Desired size of the EKS node group"
  type        = number
  default     = 2
}

variable "rds_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.medium"
}

variable "rds_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}

variable "rds_multi_az" {
  description = "Enable Multi-AZ for RDS"
  type        = bool
  default     = false
}

variable "redis_node_type" {
  description = "ElastiCache Redis node type"
  type        = string
  default     = "cache.t3.micro"
}

variable "redis_num_cache_nodes" {
  description = "Number of ElastiCache cache nodes"
  type        = number
  default     = 1
}

variable "domain_name" {
  description = "Domain name for the application (e.g., aiengineeringbuddy.com)"
  type        = string
  default     = ""
}

variable "create_route53_zone" {
  description = "Whether to create a Route53 hosted zone"
  type        = bool
  default     = false
}

variable "enable_network" {
  description = "Whether to create network resources (VPC, subnets, NAT, endpoints)"
  type        = bool
  default     = true
}

variable "enable_eks_cluster" {
  description = "Whether to create an EKS cluster"
  type        = bool
  default     = true
}

variable "enable_registry" {
  description = "Whether to create ECR repositories"
  type        = bool
  default     = true
}

variable "enable_rds_mysql" {
  description = "Whether to create RDS MySQL instance"
  type        = bool
  default     = true
}

variable "enable_rds_postgresql" {
  description = "Whether to create RDS PostgreSQL instance (for SonarQube)"
  type        = bool
  default     = true
}

variable "enable_elasticache_redis" {
  description = "Whether to create ElastiCache Redis cluster"
  type        = bool
  default     = true
}

variable "enable_s3_storage" {
  description = "Whether to create S3 storage buckets"
  type        = bool
  default     = true
}

variable "enable_secrets_manager" {
  description = "Whether to create Secrets Manager secrets"
  type        = bool
  default     = true
}

variable "enable_ingress" {
  description = "Whether to create ingress resources (ALB IAM, ACM, Route53)"
  type        = bool
  default     = false
}

variable "enable_observability" {
  description = "Whether to create observability resources (CloudWatch)"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}