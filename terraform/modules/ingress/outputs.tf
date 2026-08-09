output "lb_controller_role_arn" {
  description = "ARN of the AWS Load Balancer Controller IAM role"
  value       = var.cluster_oidc_url != "" ? aws_iam_role.lb_controller[0].arn : null
}

output "external_dns_role_arn" {
  description = "ARN of the External DNS IAM role"
  value       = var.cluster_oidc_url != "" ? aws_iam_role.external_dns[0].arn : null
}

output "acm_certificate_arn" {
  description = "ARN of the ACM certificate"
  value       = local.has_domain ? aws_acm_certificate.this[0].arn : null
}

output "route53_zone_id" {
  description = "ID of the Route53 hosted zone"
  value       = local.has_domain ? aws_route53_zone.this[0].zone_id : null
}

output "route53_zone_name" {
  description = "Name of the Route53 hosted zone"
  value       = local.has_domain ? aws_route53_zone.this[0].name : null
}

output "alb_arn" {
  description = "ARN of the ALB"
  value       = local.has_domain ? aws_lb.this[0].arn : null
}

output "alb_dns_name" {
  description = "DNS name of the ALB"
  value       = local.has_domain ? aws_lb.this[0].dns_name : null
}

output "alb_zone_id" {
  description = "Zone ID of the ALB"
  value       = local.has_domain ? aws_lb.this[0].zone_id : null
}

output "waf_arn" {
  description = "ARN of the WAF Web ACL"
  value       = var.enable_waf ? aws_wafv2_web_acl.this[0].arn : null
}

output "app_url" {
  description = "URL of the application"
  value       = local.has_domain ? "https://${var.environment}.${var.domain_name}" : null
}

output "domain_name" {
  description = "Domain name configured"
  value       = var.domain_name != "" ? var.domain_name : null
}