locals {
  prefix = "${var.project_name}-${var.environment}"
}

#--------------------------------------------------------------
# S3 Buckets
#--------------------------------------------------------------
resource "aws_s3_bucket" "uploads" {
  count         = var.enable_uploads_bucket ? 1 : 0
  bucket        = "${local.prefix}-uploads"
  force_destroy = var.environment != "prod"

  tags = merge(var.tags, {
    Name        = "${local.prefix}-uploads"
    Environment = var.environment
  })
}

resource "aws_s3_bucket" "artifacts" {
  count         = var.enable_artifacts_bucket ? 1 : 0
  bucket        = "${local.prefix}-artifacts"
  force_destroy = var.environment != "prod"

  tags = merge(var.tags, {
    Name        = "${local.prefix}-artifacts"
    Environment = var.environment
  })
}

resource "aws_s3_bucket" "transactions" {
  count         = var.enable_transactions_bucket ? 1 : 0
  bucket        = "${local.prefix}-transactions"
  force_destroy = var.environment != "prod"

  tags = merge(var.tags, {
    Name        = "${local.prefix}-transactions"
    Environment = var.environment
  })
}

resource "aws_s3_bucket" "logs" {
  count         = var.enable_logs_bucket ? 1 : 0
  bucket        = "${local.prefix}-logs"
  force_destroy = var.environment != "prod"

  tags = merge(var.tags, {
    Name        = "${local.prefix}-logs"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# Block Public Access (all buckets)
#--------------------------------------------------------------
resource "aws_s3_bucket_public_access_block" "uploads" {
  count  = var.enable_uploads_bucket ? 1 : 0
  bucket = aws_s3_bucket.uploads[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "artifacts" {
  count  = var.enable_artifacts_bucket ? 1 : 0
  bucket = aws_s3_bucket.artifacts[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "transactions" {
  count  = var.enable_transactions_bucket ? 1 : 0
  bucket = aws_s3_bucket.transactions[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "logs" {
  count  = var.enable_logs_bucket ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

#--------------------------------------------------------------
# Server-Side Encryption
#--------------------------------------------------------------
resource "aws_s3_bucket_server_side_encryption_configuration" "uploads" {
  count  = var.enable_uploads_bucket ? 1 : 0
  bucket = aws_s3_bucket.uploads[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "artifacts" {
  count  = var.enable_artifacts_bucket ? 1 : 0
  bucket = aws_s3_bucket.artifacts[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "transactions" {
  count  = var.enable_transactions_bucket ? 1 : 0
  bucket = aws_s3_bucket.transactions[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  count  = var.enable_logs_bucket ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

#--------------------------------------------------------------
# Lifecycle Policies
#--------------------------------------------------------------
resource "aws_s3_bucket_lifecycle_configuration" "uploads" {
  count  = var.enable_uploads_bucket ? 1 : 0
  bucket = aws_s3_bucket.uploads[0].id

  rule {
    id     = "expire-uploads"
    status = "Enabled"

    filter {
      prefix = ""
    }

    expiration {
      days = var.uploads_expiration_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "artifacts" {
  count  = var.enable_artifacts_bucket ? 1 : 0
  bucket = aws_s3_bucket.artifacts[0].id

  rule {
    id     = "expire-old-artifacts"
    status = "Enabled"

    filter {
      prefix = ""
    }

    expiration {
      days = 180
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "transactions" {
  count  = var.enable_transactions_bucket ? 1 : 0
  bucket = aws_s3_bucket.transactions[0].id

  rule {
    id     = "archive-transactions"
    status = "Enabled"

    filter {
      prefix = ""
    }

    transition {
      days          = var.logs_ia_transition_days
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 180
      storage_class = "GLACIER"
    }

    expiration {
      days = 365
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  count  = var.enable_logs_bucket ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  rule {
    id     = "archive-logs"
    status = "Enabled"

    filter {
      prefix = ""
    }

    transition {
      days          = var.logs_ia_transition_days
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = var.logs_glacier_transition_days
      storage_class = "GLACIER"
    }

    expiration {
      days = var.logs_expiration_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

#--------------------------------------------------------------
# Versioning
#--------------------------------------------------------------
resource "aws_s3_bucket_versioning" "uploads" {
  count  = var.enable_uploads_bucket ? 1 : 0
  bucket = aws_s3_bucket.uploads[0].id

  versioning_configuration {
    status = var.environment == "prod" ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_versioning" "artifacts" {
  count  = var.enable_artifacts_bucket ? 1 : 0
  bucket = aws_s3_bucket.artifacts[0].id

  versioning_configuration {
    status = var.environment == "prod" ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_versioning" "transactions" {
  count  = var.enable_transactions_bucket ? 1 : 0
  bucket = aws_s3_bucket.transactions[0].id

  versioning_configuration {
    status = var.environment == "prod" ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_versioning" "logs" {
  count  = var.enable_logs_bucket ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  versioning_configuration {
    status = var.environment == "prod" ? "Enabled" : "Suspended"
  }
}