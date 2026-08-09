provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "ai-engineering-buddy"
      Environment = var.environment
      ManagedBy   = "terraform"
      CreatedAt   = "2026-08-09"
    }
  }
}