locals {
  prefix = "${var.project_name}-${var.environment}"
}

#--------------------------------------------------------------
# ECR Repositories
#--------------------------------------------------------------
resource "aws_ecr_repository" "this" {
  for_each = toset(var.repositories)

  name                 = "${local.prefix}/${each.value}"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = var.image_scan_on_push
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = merge(var.tags, {
    Name        = "${local.prefix}/${each.value}"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# Lifecycle Policies (expire old untagged images)
#--------------------------------------------------------------
resource "aws_ecr_lifecycle_policy" "this" {
  for_each = aws_ecr_repository.this

  repository = each.value.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images older than 14 days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 14
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Keep last 10 tagged images"
        selection = {
          tagStatus   = "tagged"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

#--------------------------------------------------------------
# IAM Policy: Pull access for EKS cluster nodes
#--------------------------------------------------------------
resource "aws_iam_policy" "ecr_pull" {
  name        = "${local.prefix}-ecr-pull-policy"
  description = "Allow ECR pull access for EKS nodes"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer",
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
        ]
        Resource = ["*"]
      }
    ]
  })

  tags = merge(var.tags, {
    Name        = "${local.prefix}-ecr-pull-policy"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# IAM Policy: Push access for CI/CD
#--------------------------------------------------------------
resource "aws_iam_policy" "ecr_push" {
  name        = "${local.prefix}-ecr-push-policy"
  description = "Allow ECR push access for CI/CD"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:CompleteLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:InitiateLayerUpload",
          "ecr:BatchCheckLayerAvailability",
          "ecr:PutImage",
          "ecr:GetAuthorizationToken",
          "ecr:DescribeRepositories",
          "ecr:ListImages",
        ]
        Resource = [for repo in aws_ecr_repository.this : repo.arn]
      }
    ]
  })

  tags = merge(var.tags, {
    Name        = "${local.prefix}-ecr-push-policy"
    Environment = var.environment
  })
}