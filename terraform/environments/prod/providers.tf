provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = "ai-engineering-buddy"
      Environment = "prod"
      ManagedBy   = "terraform"
      CostCenter  = "production"
    }
  }
}