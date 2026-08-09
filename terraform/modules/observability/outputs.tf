output "log_group_names" {
  description = "Map of CloudWatch log group names"
  value = {
    cluster      = aws_cloudwatch_log_group.cluster.name
    containers   = aws_cloudwatch_log_group.containers.name
    app          = aws_cloudwatch_log_group.app.name
    rds_mysql    = aws_cloudwatch_log_group.rds_mysql.name
    rds_postgres = aws_cloudwatch_log_group.rds_postgresql.name
    alb          = aws_cloudwatch_log_group.alb.name
  }
}

output "log_group_arns" {
  description = "Map of CloudWatch log group ARNs"
  value = {
    cluster      = aws_cloudwatch_log_group.cluster.arn
    containers   = aws_cloudwatch_log_group.containers.arn
    app          = aws_cloudwatch_log_group.app.arn
    rds_mysql    = aws_cloudwatch_log_group.rds_mysql.arn
    rds_postgres = aws_cloudwatch_log_group.rds_postgresql.arn
    alb          = aws_cloudwatch_log_group.alb.arn
  }
}

output "cloudwatch_agent_policy_arn" {
  description = "ARN of the CloudWatch agent IAM policy"
  value       = aws_iam_policy.cloudwatch_agent.arn
}

output "xray_policy_arn" {
  description = "ARN of the X-Ray IAM policy"
  value       = var.enable_xray ? aws_iam_policy.xray[0].arn : null
}

output "dashboard_name" {
  description = "Name of the CloudWatch dashboard"
  value       = var.enable_dashboard ? aws_cloudwatch_dashboard.main[0].dashboard_name : null
}

output "dashboard_arn" {
  description = "ARN of the CloudWatch dashboard"
  value       = var.enable_dashboard ? aws_cloudwatch_dashboard.main[0].dashboard_arn : null
}