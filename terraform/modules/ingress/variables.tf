variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for ALB"
  type        = list(string)
}

variable "cluster_oidc_url" {
  description = "EKS cluster OIDC provider URL"
  type        = string
  default     = ""
}

variable "cluster_oidc_arn" {
  description = "EKS cluster OIDC provider ARN"
  type        = string
  default     = ""
}

variable "domain_name" {
  description = "Domain name (e.g., aiengineeringbuddy.com)"
  type        = string
  default     = ""
}

variable "create_route53_zone" {
  description = "Whether to create a Route53 hosted zone"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}

variable "enable_waf" {
  description = "Enable WAF for the ALB"
  type        = bool
  default     = false
}