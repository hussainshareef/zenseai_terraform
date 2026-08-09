bucket         = "aieb-terraform-state-dev"
key            = "dev/terraform.tfstate"
region         = "ap-south-1"
encrypt        = true
dynamodb_table = "aieb-terraform-state-lock-dev"