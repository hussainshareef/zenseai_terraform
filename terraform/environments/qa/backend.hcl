bucket         = "aieb-terraform-state-qa"
key            = "qa/terraform.tfstate"
region         = "ap-south-1"
encrypt        = true
dynamodb_table = "aieb-terraform-state-lock-qa"