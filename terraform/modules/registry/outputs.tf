output "repository_urls" {
  description = "Map of repository names to repository URLs"
  value = {
    for k, repo in aws_ecr_repository.this : k => repo.repository_url
  }
}

output "repository_arns" {
  description = "Map of repository names to ARNs"
  value = {
    for k, repo in aws_ecr_repository.this : k => repo.arn
  }
}

output "ecr_pull_policy_arn" {
  description = "ARN of the ECR pull IAM policy"
  value       = aws_iam_policy.ecr_pull.arn
}

output "ecr_push_policy_arn" {
  description = "ARN of the ECR push IAM policy"
  value       = aws_iam_policy.ecr_push.arn
}