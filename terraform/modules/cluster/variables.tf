variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
}

variable "node_instance_types" {
  description = "EC2 instance types for node groups"
  type        = list(string)
}

variable "node_group_min_size" {
  description = "Minimum node group size"
  type        = number
}

variable "node_group_max_size" {
  description = "Maximum node group size"
  type        = number
}

variable "node_group_desired_size" {
  description = "Desired node group size"
  type        = number
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for EKS"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "Public subnet IDs"
  type        = list(string)
}

variable "cluster_security_group_id" {
  description = "Security group ID for the cluster"
  type        = string
}

variable "node_security_group_id" {
  description = "Security group ID for the nodes"
  type        = string
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "endpoint_private_access" {
  description = "Enable private API endpoint"
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Enable public API endpoint for CI/CD"
  type        = bool
  default     = true
}

variable "public_access_cidrs" {
  description = "CIDRs for public API endpoint access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}