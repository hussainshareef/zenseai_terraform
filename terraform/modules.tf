locals {
  env_prefix = "${var.project_name}-${var.environment}"
}

#--------------------------------------------------------------
# Network Module (VPC, Subnets, NAT, Endpoints)
#--------------------------------------------------------------
module "network" {
  count = var.enable_network ? 1 : 0

  source = "./modules/network"

  environment          = var.environment
  project_name         = var.project_name
  region               = var.aws_region
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  private_subnet_cidrs = var.private_subnet_cidrs
  public_subnet_cidrs  = var.public_subnet_cidrs
  tags                 = var.tags
}

#--------------------------------------------------------------
# Secrets Module
#--------------------------------------------------------------
module "secrets" {
  count = var.enable_secrets_manager ? 1 : 0

  source = "./modules/secrets"

  environment  = var.environment
  project_name = var.project_name
  tags         = var.tags
}

#--------------------------------------------------------------
# Registry Module (ECR)
#--------------------------------------------------------------
module "registry" {
  count = var.enable_registry ? 1 : 0

  source = "./modules/registry"

  environment  = var.environment
  project_name = var.project_name
  tags         = var.tags
}

#--------------------------------------------------------------
# Cluster Module (EKS)
#--------------------------------------------------------------
module "cluster" {
  count = var.enable_eks_cluster ? 1 : 0

  source = "./modules/cluster"

  environment               = var.environment
  project_name              = var.project_name
  region                    = var.aws_region
  cluster_version           = var.cluster_version
  node_instance_types       = var.node_instance_types
  node_group_min_size       = var.node_group_min_size
  node_group_max_size       = var.node_group_max_size
  node_group_desired_size   = var.node_group_desired_size
  vpc_id                    = try(module.network[0].vpc_id, "")
  private_subnet_ids        = try(module.network[0].private_subnet_ids, [])
  public_subnet_ids         = try(module.network[0].public_subnet_ids, [])
  cluster_security_group_id = try(module.network[0].cluster_security_group_id, "")
  node_security_group_id    = try(module.network[0].node_security_group_id, "")
  tags                      = var.tags
}

#--------------------------------------------------------------
# Database Module (RDS)
#--------------------------------------------------------------
module "database" {
  count = var.enable_rds_mysql || var.enable_rds_postgresql ? 1 : 0

  source = "./modules/database"

  environment                = var.environment
  project_name               = var.project_name
  vpc_id                     = try(module.network[0].vpc_id, "")
  private_subnet_ids         = try(module.network[0].private_subnet_ids, [])
  database_security_group_id = try(module.network[0].database_security_group_id, "")
  rds_instance_class         = var.rds_instance_class
  rds_allocated_storage      = var.rds_allocated_storage
  rds_multi_az               = var.rds_multi_az
  enable_rds_mysql           = var.enable_rds_mysql
  enable_rds_postgresql      = var.enable_rds_postgresql
  tags                       = var.tags
}

#--------------------------------------------------------------
# Cache Module (ElastiCache Redis)
#--------------------------------------------------------------
module "cache" {
  count = var.enable_elasticache_redis ? 1 : 0

  source = "./modules/cache"

  environment             = var.environment
  project_name            = var.project_name
  vpc_id                  = try(module.network[0].vpc_id, "")
  private_subnet_ids      = try(module.network[0].private_subnet_ids, [])
  cache_security_group_id = try(module.network[0].cache_security_group_id, "")
  redis_node_type         = var.redis_node_type
  redis_num_cache_nodes   = var.redis_num_cache_nodes
  tags                    = var.tags
}

#--------------------------------------------------------------
# Storage Module (S3)
#--------------------------------------------------------------
module "storage" {
  count = var.enable_s3_storage ? 1 : 0

  source = "./modules/storage"

  environment  = var.environment
  project_name = var.project_name
  tags         = var.tags
}

#--------------------------------------------------------------
# Ingress Module (ALB, Route53, ACM, WAF)
#--------------------------------------------------------------
module "ingress" {
  count = var.enable_ingress ? 1 : 0

  source = "./modules/ingress"

  environment         = var.environment
  project_name        = var.project_name
  vpc_id              = try(module.network[0].vpc_id, "")
  public_subnet_ids   = try(module.network[0].public_subnet_ids, [])
  cluster_oidc_url    = try(module.cluster[0].cluster_oidc_url, "")
  cluster_oidc_arn    = try(module.cluster[0].cluster_oidc_arn, "")
  domain_name         = var.domain_name
  create_route53_zone = var.create_route53_zone
  tags                = var.tags
}

#--------------------------------------------------------------
# Observability Module (CloudWatch, X-Ray, Dashboards)
#--------------------------------------------------------------
module "observability" {
  count = var.enable_observability ? 1 : 0

  source = "./modules/observability"

  environment  = var.environment
  project_name = var.project_name
  tags         = var.tags
}