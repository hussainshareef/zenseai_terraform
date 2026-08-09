bucket         = "aieb-terraform-state-prod"
key            = "prod/terraform.tfstate"
region         = "ap-south-1"
encrypt        = true
dynamodb_table = "aieb-terraform-state-lock-prod"