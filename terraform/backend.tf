terraform {
  backend "s3" {
    # These values are set in environment-specific backend.hcl files
    # or passed via -backend-config during terraform init
    #
    # Example:
    #   terraform init -backend-config=environment/dev/backend.hcl
    #
    # Default values shown here as placeholders only.
    # Override per environment.
    bucket         = "aieb-terraform-state"
    key            = "terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = "aieb-terraform-state-lock"
  }
}