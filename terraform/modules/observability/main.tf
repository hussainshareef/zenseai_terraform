locals {
  prefix = "${var.project_name}-${var.environment}"
}

#--------------------------------------------------------------
# CloudWatch Log Groups
#--------------------------------------------------------------
resource "aws_cloudwatch_log_group" "cluster" {
  name              = "/aws/eks/${local.prefix}/cluster"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name        = "/aws/eks/${local.prefix}/cluster"
    Environment = var.environment
  })
}

resource "aws_cloudwatch_log_group" "containers" {
  name              = "/aws/eks/${local.prefix}/containers"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name        = "/aws/eks/${local.prefix}/containers"
    Environment = var.environment
  })
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/aws/app/${local.prefix}/application"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name        = "/aws/app/${local.prefix}/application"
    Environment = var.environment
  })
}

resource "aws_cloudwatch_log_group" "rds_mysql" {
  name              = "/aws/rds/${local.prefix}/mysql"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name        = "/aws/rds/${local.prefix}/mysql"
    Environment = var.environment
  })
}

resource "aws_cloudwatch_log_group" "rds_postgresql" {
  name              = "/aws/rds/${local.prefix}/postgresql"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name        = "/aws/rds/${local.prefix}/postgresql"
    Environment = var.environment
  })
}

resource "aws_cloudwatch_log_group" "alb" {
  name              = "/aws/alb/${local.prefix}/access-logs"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name        = "/aws/alb/${local.prefix}/access-logs"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# IAM Policy for CloudWatch Agent (running on EKS nodes)
#--------------------------------------------------------------
resource "aws_iam_policy" "cloudwatch_agent" {
  name        = "${local.prefix}-cloudwatch-agent-policy"
  description = "Allow CloudWatch agent to push metrics and logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData",
          "cloudwatch:GetMetricStatistics",
          "cloudwatch:ListMetrics",
          "logs:PutLogEvents",
          "logs:CreateLogStream",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams",
          "logs:PutRetentionPolicy",
        ]
        Resource = ["*"]
      }
    ]
  })

  tags = merge(var.tags, {
    Name        = "${local.prefix}-cloudwatch-agent-policy"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# CloudWatch Dashboard
#--------------------------------------------------------------
resource "aws_cloudwatch_dashboard" "main" {
  count = var.enable_dashboard ? 1 : 0

  dashboard_name = "${local.prefix}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "text"
        properties = {
          markdown = "# AI Engineering Buddy - ${var.environment} Dashboard\nResource monitoring for ${var.environment} environment."
        }
        x      = 0
        y      = 0
        width  = 24
        height = 2
      },
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/ECS", "CPUUtilization", { stat = "Average" }],
            ["AWS/ECS", "MemoryUtilization", { stat = "Average" }]
          ]
          period = 300
          stat   = "Average"
          region = "ap-south-1"
          title  = "ECS Cluster CPU & Memory"
        }
        x      = 0
        y      = 2
        width  = 12
        height = 6
      },
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/RDS", "CPUUtilization", { stat = "Average" }],
            ["AWS/RDS", "DatabaseConnections", { stat = "Average" }],
            ["AWS/RDS", "FreeStorageSpace", { stat = "Average" }]
          ]
          period = 300
          stat   = "Average"
          region = "ap-south-1"
          title  = "RDS MySQL Metrics"
        }
        x      = 12
        y      = 2
        width  = 12
        height = 6
      },
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/ElastiCache", "CPUUtilization", { stat = "Average" }],
            ["AWS/ElastiCache", "CacheHits", { stat = "Sum" }],
            ["AWS/ElastiCache", "CacheMisses", { stat = "Sum" }]
          ]
          period = 300
          stat   = "Average"
          region = "ap-south-1"
          title  = "ElastiCache Redis Metrics"
        }
        x      = 0
        y      = 8
        width  = 12
        height = 6
      },
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", { stat = "Sum" }],
            ["AWS/ApplicationELB", "TargetResponseTime", { stat = "Average" }],
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", { stat = "Sum" }]
          ]
          period = 300
          stat   = "Sum"
          region = "ap-south-1"
          title  = "ALB Metrics"
        }
        x      = 12
        y      = 8
        width  = 12
        height = 6
      },
      {
        type = "log"
        properties = {
          query  = "SOURCE '/aws/eks/${local.prefix}/cluster' | fields @timestamp, @message\n| sort @timestamp desc\n| limit 20"
          region = "ap-south-1"
          title  = "EKS Cluster Logs (Last 20)"
        }
        x      = 0
        y      = 14
        width  = 24
        height = 6
      }
    ]
  })
}

#--------------------------------------------------------------
# X-Ray Tracing (optional)
#--------------------------------------------------------------
resource "aws_iam_policy" "xray" {
  count = var.enable_xray ? 1 : 0

  name        = "${local.prefix}-xray-policy"
  description = "Allow X-Ray daemon to send trace data"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "xray:PutTraceSegments",
          "xray:PutTelemetryRecords",
          "xray:GetSamplingRules",
          "xray:GetSamplingTargets",
          "xray:GetSamplingStatisticSummaries",
        ]
        Resource = ["*"]
      }
    ]
  })

  tags = merge(var.tags, {
    Name        = "${local.prefix}-xray-policy"
    Environment = var.environment
  })
}