variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}

variable "enable_uploads_bucket" {
  description = "Create uploads bucket"
  type        = bool
  default     = true
}

variable "enable_artifacts_bucket" {
  description = "Create artifacts bucket"
  type        = bool
  default     = true
}

variable "enable_transactions_bucket" {
  description = "Create transactions bucket"
  type        = bool
  default     = true
}

variable "enable_logs_bucket" {
  description = "Create logs bucket"
  type        = bool
  default     = true
}

variable "uploads_expiration_days" {
  description = "Days before uploads are expired"
  type        = number
  default     = 90
}

variable "logs_ia_transition_days" {
  description = "Days before logs transition to IA"
  type        = number
  default     = 30
}

variable "logs_glacier_transition_days" {
  description = "Days before logs transition to Glacier"
  type        = number
  default     = 90
}

variable "logs_expiration_days" {
  description = "Days before logs are expired"
  type        = number
  default     = 365
}