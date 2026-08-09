variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "repositories" {
  description = "List of ECR repository names"
  type        = list(string)
  default = [
    "app",
    "api",
    "worker",
    "sonarqube",
    "nginx"
  ]
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}

variable "image_scan_on_push" {
  description = "Enable image scanning on push"
  type        = bool
  default     = true
}