module "network" {
  source = "../../modules/network"

  environment          = var.environment
  project_name         = var.project_name
  region               = var.aws_region
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  private_subnet_cidrs = var.private_subnet_cidrs
  public_subnet_cidrs  = var.public_subnet_cidrs
  single_nat_gateway   = var.single_nat_gateway
  tags                 = var.tags
}

module "secrets" {
  source = "../../modules/secrets"

  environment  = var.environment
  project_name = var.project_name
  tags         = var.tags

  depends_on = [module.network]
}

module "registry" {
  source = "../../modules/registry"

  environment        = var.environment
  project_name       = var.project_name
  image_scan_on_push = true
  tags               = var.tags
}

module "cluster" {
  source = "../../modules/cluster"

  environment               = var.environment
  project_name              = var.project_name
  region                    = var.aws_region
  cluster_version           = var.cluster_version
  node_instance_types       = var.node_instance_types
  node_group_min_size       = var.node_group_min_size
  node_group_max_size       = var.node_group_max_size
  node_group_desired_size   = var.node_group_desired_size
  vpc_id                    = module.network.vpc_id
  private_subnet_ids        = module.network.private_subnet_ids
  public_subnet_ids         = module.network.public_subnet_ids
  cluster_security_group_id = module.network.cluster_security_group_id
  node_security_group_id    = module.network.node_security_group_id
  tags                      = var.tags

  depends_on = [module.network, module.secrets]
}

module "database" {
  source = "../../modules/database"

  environment                = var.environment
  project_name               = var.project_name
  vpc_id                     = module.network.vpc_id
  private_subnet_ids         = module.network.private_subnet_ids
  database_security_group_id = module.network.database_security_group_id
  rds_instance_class         = var.rds_instance_class
  rds_allocated_storage      = var.rds_allocated_storage
  rds_multi_az               = var.rds_multi_az
  backup_retention_period    = 30
  mysql_storage_max          = 500
  postgresql_storage_max     = 500
  tags                       = var.tags

  depends_on = [module.network, module.secrets]
}

module "cache" {
  source = "../../modules/cache"

  environment              = var.environment
  project_name             = var.project_name
  vpc_id                   = module.network.vpc_id
  private_subnet_ids       = module.network.private_subnet_ids
  cache_security_group_id  = module.network.cache_security_group_id
  redis_node_type          = var.redis_node_type
  redis_num_cache_nodes    = var.redis_num_cache_nodes
  snapshot_retention_limit = 30
  tags                     = var.tags

  depends_on = [module.network]
}

module "storage" {
  source = "../../modules/storage"

  environment  = var.environment
  project_name = var.project_name
  tags         = var.tags
}

module "ingress" {
  source = "../../modules/ingress"

  environment         = var.environment
  project_name        = var.project_name
  vpc_id              = module.network.vpc_id
  public_subnet_ids   = module.network.public_subnet_ids
  cluster_oidc_url    = module.cluster.cluster_oidc_url
  cluster_oidc_arn    = module.cluster.cluster_oidc_arn
  domain_name         = var.domain_name
  create_route53_zone = var.create_route53_zone
  enable_waf          = true
  tags                = var.tags

  depends_on = [module.network, module.cluster]
}

module "observability" {
  source = "../../modules/observability"

  environment        = var.environment
  project_name       = var.project_name
  log_retention_days = 90
  enable_dashboard   = true
  enable_xray        = true
  tags               = var.tags
}