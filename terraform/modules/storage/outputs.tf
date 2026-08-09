output "bucket_names" {
  description = "Map of bucket names"
  value = {
    uploads      = var.enable_uploads_bucket ? aws_s3_bucket.uploads[0].id : null
    artifacts    = var.enable_artifacts_bucket ? aws_s3_bucket.artifacts[0].id : null
    transactions = var.enable_transactions_bucket ? aws_s3_bucket.transactions[0].id : null
    logs         = var.enable_logs_bucket ? aws_s3_bucket.logs[0].id : null
  }
}

output "bucket_arns" {
  description = "Map of bucket ARNs"
  value = {
    uploads      = var.enable_uploads_bucket ? aws_s3_bucket.uploads[0].arn : null
    artifacts    = var.enable_artifacts_bucket ? aws_s3_bucket.artifacts[0].arn : null
    transactions = var.enable_transactions_bucket ? aws_s3_bucket.transactions[0].arn : null
    logs         = var.enable_logs_bucket ? aws_s3_bucket.logs[0].arn : null
  }
}

output "uploads_bucket_id" {
  description = "ID of the uploads bucket"
  value       = var.enable_uploads_bucket ? aws_s3_bucket.uploads[0].id : null
}

output "artifacts_bucket_id" {
  description = "ID of the artifacts bucket"
  value       = var.enable_artifacts_bucket ? aws_s3_bucket.artifacts[0].id : null
}

output "transactions_bucket_id" {
  description = "ID of the transactions bucket"
  value       = var.enable_transactions_bucket ? aws_s3_bucket.transactions[0].id : null
}

output "logs_bucket_id" {
  description = "ID of the logs bucket"
  value       = var.enable_logs_bucket ? aws_s3_bucket.logs[0].id : null
}