locals {
  prefix     = "${var.project_name}-${var.environment}"
  has_domain = var.domain_name != "" && var.create_route53_zone
}

#--------------------------------------------------------------
# IAM Role for AWS Load Balancer Controller (IRSA)
#--------------------------------------------------------------
resource "aws_iam_role" "lb_controller" {
  count = var.cluster_oidc_url != "" ? 1 : 0

  name = "${local.prefix}-lb-controller-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.cluster_oidc_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.cluster_oidc_url, "https://", "")}:sub" = "system:serviceaccount:kube-system:aws-load-balancer-controller"
          }
        }
      }
    ]
  })

  tags = merge(var.tags, {
    Name        = "${local.prefix}-lb-controller-role"
    Environment = var.environment
  })
}

resource "aws_iam_policy" "lb_controller" {
  count = var.cluster_oidc_url != "" ? 1 : 0

  name        = "${local.prefix}-lb-controller-policy"
  description = "IAM policy for AWS Load Balancer Controller"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeInternetGateways",
          "ec2:DescribeAddresses",
          "ec2:DescribeAccountAttributes",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSubnets",
          "ec2:DescribeVpcs",
          "ec2:DescribeNetworkInterfaces",
          "ec2:DescribeTags",
          "ec2:DescribeAvailabilityZones",
          "ec2:DescribeVpcPeeringConnections",
          "ec2:CreateSecurityGroup",
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:RevokeSecurityGroupIngress",
          "ec2:DeleteSecurityGroup",
          "ec2:ModifyNetworkInterfaceAttribute",
          "ec2:CreateNetworkInterface",
          "ec2:DeleteNetworkInterface",
          "ec2:AssignPrivateIpAddresses",
          "ec2:UnassignPrivateIpAddresses",
          "elasticloadbalancing:DescribeLoadBalancers",
          "elasticloadbalancing:DescribeLoadBalancerAttributes",
          "elasticloadbalancing:DescribeListeners",
          "elasticloadbalancing:DescribeListenerCertificates",
          "elasticloadbalancing:DescribeRules",
          "elasticloadbalancing:DescribeTargetGroups",
          "elasticloadbalancing:DescribeTargetGroupAttributes",
          "elasticloadbalancing:DescribeTargetHealth",
          "elasticloadbalancing:DescribeSSLPolicies",
          "elasticloadbalancing:CreateLoadBalancer",
          "elasticloadbalancing:CreateListener",
          "elasticloadbalancing:CreateRule",
          "elasticloadbalancing:CreateTargetGroup",
          "elasticloadbalancing:ModifyLoadBalancerAttributes",
          "elasticloadbalancing:ModifyListener",
          "elasticloadbalancing:ModifyRule",
          "elasticloadbalancing:ModifyTargetGroup",
          "elasticloadbalancing:ModifyTargetGroupAttributes",
          "elasticloadbalancing:DeleteLoadBalancer",
          "elasticloadbalancing:DeleteListener",
          "elasticloadbalancing:DeleteRule",
          "elasticloadbalancing:DeleteTargetGroup",
          "elasticloadbalancing:SetIpAddressType",
          "elasticloadbalancing:SetSecurityGroups",
          "elasticloadbalancing:SetSubnets",
          "elasticloadbalancing:AddTags",
          "elasticloadbalancing:RemoveTags",
          "elasticloadbalancing:RegisterTargets",
          "elasticloadbalancing:DeregisterTargets",
          "cognito-idp:DescribeUserPoolClient",
          "iam:CreateServiceLinkedRole",
          "waf-regional:GetWebACL",
          "waf-regional:GetWebACLForResource",
          "waf-regional:AssociateWebACL",
          "waf-regional:DisassociateWebACL",
          "shield:CreateProtection",
          "shield:DeleteProtection",
          "shield:DescribeProtection",
          "shield:GetSubscriptionState",
        ]
        Resource = ["*"]
      }
    ]
  })

  tags = merge(var.tags, {
    Name        = "${local.prefix}-lb-controller-policy"
    Environment = var.environment
  })
}

resource "aws_iam_role_policy_attachment" "lb_controller" {
  count = var.cluster_oidc_url != "" ? 1 : 0

  policy_arn = aws_iam_policy.lb_controller[0].arn
  role       = aws_iam_role.lb_controller[0].name
}

#--------------------------------------------------------------
# External DNS IAM Role (IRSA)
#--------------------------------------------------------------
resource "aws_iam_role" "external_dns" {
  count = var.cluster_oidc_url != "" ? 1 : 0

  name = "${local.prefix}-external-dns-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.cluster_oidc_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.cluster_oidc_url, "https://", "")}:sub" = "system:serviceaccount:kube-system:external-dns"
          }
        }
      }
    ]
  })

  tags = merge(var.tags, {
    Name        = "${local.prefix}-external-dns-role"
    Environment = var.environment
  })
}

resource "aws_iam_policy" "external_dns" {
  count = var.cluster_oidc_url != "" ? 1 : 0

  name        = "${local.prefix}-external-dns-policy"
  description = "IAM policy for External DNS"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets",
          "route53:ListHostedZones",
          "route53:GetHostedZone",
        ]
        Resource = ["*"]
      }
    ]
  })

  tags = merge(var.tags, {
    Name        = "${local.prefix}-external-dns-policy"
    Environment = var.environment
  })
}

resource "aws_iam_role_policy_attachment" "external_dns" {
  count = var.cluster_oidc_url != "" ? 1 : 0

  policy_arn = aws_iam_policy.external_dns[0].arn
  role       = aws_iam_role.external_dns[0].name
}

#--------------------------------------------------------------
# ACM Certificate (if domain is provided)
#--------------------------------------------------------------
resource "aws_acm_certificate" "this" {
  count = local.has_domain ? 1 : 0

  domain_name               = var.domain_name
  subject_alternative_names = ["*.${var.domain_name}"]
  validation_method         = "DNS"

  tags = merge(var.tags, {
    Name        = "${local.prefix}-cert"
    Environment = var.environment
  })

  lifecycle {
    create_before_destroy = true
  }
}

#--------------------------------------------------------------
# Route53 Hosted Zone
#--------------------------------------------------------------
resource "aws_route53_zone" "this" {
  count = local.has_domain ? 1 : 0

  name = var.domain_name

  tags = merge(var.tags, {
    Name        = "${local.prefix}-zone"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# Route53 DNS Validation Records (for ACM)
#--------------------------------------------------------------
resource "aws_route53_record" "cert_validation" {
  count = local.has_domain ? 1 : 0

  zone_id = aws_route53_zone.this[0].zone_id
  name    = tolist(aws_acm_certificate.this[0].domain_validation_options)[0].resource_record_name
  type    = tolist(aws_acm_certificate.this[0].domain_validation_options)[0].resource_record_type
  records = [tolist(aws_acm_certificate.this[0].domain_validation_options)[0].resource_record_value]
  ttl     = 60
}

resource "aws_acm_certificate_validation" "this" {
  count = local.has_domain ? 1 : 0

  certificate_arn         = aws_acm_certificate.this[0].arn
  validation_record_fqdns = [aws_route53_record.cert_validation[0].fqdn]
}

#--------------------------------------------------------------
# Route53 Environment Records
#--------------------------------------------------------------
resource "aws_route53_record" "app" {
  count = local.has_domain ? 1 : 0

  zone_id = aws_route53_zone.this[0].zone_id
  name    = "${var.environment}.${var.domain_name}"
  type    = "A"

  alias {
    name                   = "dualstack.${aws_lb.this[0].dns_name}"
    zone_id                = aws_lb.this[0].zone_id
    evaluate_target_health = true
  }
}

#--------------------------------------------------------------
# ALB (provisioned via Terraform as a reference, but actual
# ALB is created by AWS Load Balancer Controller in Kubernetes.
# This is a placeholder ALB for the Route53 alias target.)
#--------------------------------------------------------------
resource "aws_lb" "this" {
  count = local.has_domain ? 1 : 0

  name               = "${local.prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [] # Managed by AWS LB Controller
  subnets            = var.public_subnet_ids

  enable_deletion_protection = var.environment == "prod"

  tags = merge(var.tags, {
    Name        = "${local.prefix}-alb"
    Environment = var.environment
  })
}

#--------------------------------------------------------------
# WAF Web ACL (optional, for prod)
#--------------------------------------------------------------
resource "aws_wafv2_web_acl" "this" {
  count = var.enable_waf ? 1 : 0

  name        = "${local.prefix}-waf"
  description = "WAF Web ACL for ${var.environment} ALB"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "AWS-AWSManagedRulesCommonRuleSet"
    priority = 0

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${local.prefix}-common-rules"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWS-AWSManagedRulesSQLiRuleSet"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${local.prefix}-sqli-rules"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${local.prefix}-waf"
    sampled_requests_enabled   = true
  }

  tags = merge(var.tags, {
    Name        = "${local.prefix}-waf"
    Environment = var.environment
  })
}