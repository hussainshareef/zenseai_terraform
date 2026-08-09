locals {
  prefix = "${var.project_name}-${var.environment}"
  azs    = var.availability_zones
}

#--------------------------------------------------------------
# VPC
#--------------------------------------------------------------
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(var.tags, {
    Name        = "${local.prefix}-vpc"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# Public Subnets
#--------------------------------------------------------------
resource "aws_subnet" "public" {
  count             = length(var.public_subnet_cidrs)
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = local.azs[count.index]

  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name                                    = "${local.prefix}-public-${local.azs[count.index]}"
    Environment                             = var.environment
    "kubernetes.io/role/elb"                = "1"
    "kubernetes.io/cluster/${local.prefix}" = "shared"
  })
}

#--------------------------------------------------------------
# Private Subnets
#--------------------------------------------------------------
resource "aws_subnet" "private" {
  count             = length(var.private_subnet_cidrs)
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = local.azs[count.index]

  tags = merge(var.tags, {
    Name                                    = "${local.prefix}-private-${local.azs[count.index]}"
    Environment                             = var.environment
    "kubernetes.io/role/internal-elb"       = "1"
    "kubernetes.io/cluster/${local.prefix}" = "shared"
  })
}

#--------------------------------------------------------------
# Internet Gateway
#--------------------------------------------------------------
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name        = "${local.prefix}-igw"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# Elastic IPs for NAT Gateways
#--------------------------------------------------------------
resource "aws_eip" "nat" {
  count  = var.single_nat_gateway ? 1 : length(local.azs)
  domain = "vpc"

  tags = merge(var.tags, {
    Name        = "${local.prefix}-nat-eip-${count.index + 1}"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# NAT Gateways
#--------------------------------------------------------------
resource "aws_nat_gateway" "this" {
  count             = var.single_nat_gateway ? 1 : length(local.azs)
  allocation_id     = aws_eip.nat[count.index].id
  subnet_id         = aws_subnet.public[count.index].id
  connectivity_type = "public"

  tags = merge(var.tags, {
    Name        = "${local.prefix}-nat-${count.index + 1}"
    Environment = var.environment
  })

  depends_on = [aws_internet_gateway.this]
}

#--------------------------------------------------------------
# Public Route Table
#--------------------------------------------------------------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = merge(var.tags, {
    Name        = "${local.prefix}-public-rt"
    Environment = var.environment
  })
}

resource "aws_route_table_association" "public" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

#--------------------------------------------------------------
# Private Route Tables
#--------------------------------------------------------------
resource "aws_route_table" "private" {
  count  = var.single_nat_gateway ? 1 : length(local.azs)
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this[count.index].id
  }

  tags = merge(var.tags, {
    Name        = "${local.prefix}-private-rt-${count.index + 1}"
    Environment = var.environment
  })
}

resource "aws_route_table_association" "private" {
  count          = length(aws_subnet.private)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = var.single_nat_gateway ? aws_route_table.private[0].id : aws_route_table.private[count.index].id
}

#--------------------------------------------------------------
# VPC Endpoints for AWS Services
#--------------------------------------------------------------
resource "aws_vpc_endpoint" "s3" {
  vpc_id       = aws_vpc.this.id
  service_name = "com.amazonaws.${var.region}.s3"
  route_table_ids = concat(
    [aws_route_table.public.id],
    aws_route_table.private[*].id
  )

  tags = merge(var.tags, {
    Name        = "${local.prefix}-s3-endpoint"
    Environment = var.environment
  })
}

resource "aws_vpc_endpoint" "ecr_api" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.region}.ecr.api"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpc_endpoints.id]
  private_dns_enabled = true

  tags = merge(var.tags, {
    Name        = "${local.prefix}-ecr-api-endpoint"
    Environment = var.environment
  })
}

resource "aws_vpc_endpoint" "ecr_dkr" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.region}.ecr.dkr"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpc_endpoints.id]
  private_dns_enabled = true

  tags = merge(var.tags, {
    Name        = "${local.prefix}-ecr-dkr-endpoint"
    Environment = var.environment
  })
}

resource "aws_vpc_endpoint" "secrets_manager" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.region}.secretsmanager"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpc_endpoints.id]
  private_dns_enabled = true

  tags = merge(var.tags, {
    Name        = "${local.prefix}-secretsmanager-endpoint"
    Environment = var.environment
  })
}

resource "aws_vpc_endpoint" "cloudwatch_logs" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.region}.logs"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpc_endpoints.id]
  private_dns_enabled = true

  tags = merge(var.tags, {
    Name        = "${local.prefix}-logs-endpoint"
    Environment = var.environment
  })
}

resource "aws_vpc_endpoint" "sts" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.region}.sts"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpc_endpoints.id]
  private_dns_enabled = true

  tags = merge(var.tags, {
    Name        = "${local.prefix}-sts-endpoint"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# Security Groups
#--------------------------------------------------------------
resource "aws_security_group" "cluster" {
  name        = "${local.prefix}-cluster-sg"
  description = "Security group for EKS cluster control plane"
  vpc_id      = aws_vpc.this.id

  tags = merge(var.tags, {
    Name        = "${local.prefix}-cluster-sg"
    Environment = var.environment
  })
}

resource "aws_security_group" "node" {
  name        = "${local.prefix}-node-sg"
  description = "Security group for EKS worker nodes"
  vpc_id      = aws_vpc.this.id

  tags = merge(var.tags, {
    Name        = "${local.prefix}-node-sg"
    Environment = var.environment
  })
}

resource "aws_security_group" "database" {
  name        = "${local.prefix}-database-sg"
  description = "Security group for RDS databases"
  vpc_id      = aws_vpc.this.id

  tags = merge(var.tags, {
    Name        = "${local.prefix}-database-sg"
    Environment = var.environment
  })
}

resource "aws_security_group" "cache" {
  name        = "${local.prefix}-cache-sg"
  description = "Security group for ElastiCache Redis"
  vpc_id      = aws_vpc.this.id

  tags = merge(var.tags, {
    Name        = "${local.prefix}-cache-sg"
    Environment = var.environment
  })
}

resource "aws_security_group" "alb" {
  name        = "${local.prefix}-alb-sg"
  description = "Security group for ALB"
  vpc_id      = aws_vpc.this.id

  tags = merge(var.tags, {
    Name        = "${local.prefix}-alb-sg"
    Environment = var.environment
  })
}

resource "aws_security_group" "vpc_endpoints" {
  name        = "${local.prefix}-vpc-endpoints-sg"
  description = "Security group for VPC endpoints"
  vpc_id      = aws_vpc.this.id

  tags = merge(var.tags, {
    Name        = "${local.prefix}-vpc-endpoints-sg"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# Security Group Rules
#--------------------------------------------------------------

# Cluster SG: allow HTTPS from nodes and within VPC
resource "aws_vpc_security_group_ingress_rule" "cluster_https_nodes" {
  security_group_id            = aws_security_group.cluster.id
  description                  = "Allow HTTPS from worker nodes"
  referenced_security_group_id = aws_security_group.node.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "cluster_https_vpc" {
  security_group_id = aws_security_group.cluster.id
  description       = "Allow HTTPS from VPC CIDR"
  cidr_ipv4         = aws_vpc.this.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# Node SG: allow cluster to communicate with nodes
resource "aws_vpc_security_group_ingress_rule" "node_cluster" {
  security_group_id            = aws_security_group.node.id
  description                  = "Allow cluster control plane to communicate with pods"
  referenced_security_group_id = aws_security_group.cluster.id
  from_port                    = 0
  to_port                      = 65535
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "node_self" {
  security_group_id            = aws_security_group.node.id
  description                  = "Allow node-to-node communication"
  referenced_security_group_id = aws_security_group.node.id
  from_port                    = 0
  to_port                      = 65535
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "node_https_alb" {
  security_group_id            = aws_security_group.node.id
  description                  = "Allow HTTPS from ALB to nodes"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

# Node egress: all traffic
resource "aws_vpc_security_group_egress_rule" "node_all" {
  security_group_id = aws_security_group.node.id
  description       = "Allow all outbound traffic from nodes"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# Database SG: allow MySQL/PostgreSQL from nodes
resource "aws_vpc_security_group_ingress_rule" "database_mysql" {
  security_group_id            = aws_security_group.database.id
  description                  = "Allow MySQL from EKS nodes"
  referenced_security_group_id = aws_security_group.node.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "database_postgresql" {
  security_group_id            = aws_security_group.database.id
  description                  = "Allow PostgreSQL from EKS nodes"
  referenced_security_group_id = aws_security_group.node.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

# Cache SG: allow Redis from nodes
resource "aws_vpc_security_group_ingress_rule" "cache_redis" {
  security_group_id            = aws_security_group.cache.id
  description                  = "Allow Redis from EKS nodes"
  referenced_security_group_id = aws_security_group.node.id
  from_port                    = 6379
  to_port                      = 6379
  ip_protocol                  = "tcp"
}

# ALB SG: allow HTTP/HTTPS from internet
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP from internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTPS from internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_all" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow all outbound traffic from ALB"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# VPC Endpoints SG: allow HTTPS from VPC
resource "aws_vpc_security_group_ingress_rule" "vpc_endpoints_https" {
  security_group_id = aws_security_group.vpc_endpoints.id
  description       = "Allow HTTPS from VPC CIDR"
  cidr_ipv4         = aws_vpc.this.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

