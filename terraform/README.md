# AI Engineering Buddy — Terraform Infrastructure

Infrastructure-as-Code for the AI Engineering Buddy application, deployed on **AWS EKS** (ap-south-1 / Mumbai region).

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                      AWS Cloud (ap-south-1)                      │
│                                                                  │
│  ┌──────────────────┐   ┌──────────────────┐                    │
│  │    Route53 DNS    │   │   ACM (TLS)      │                    │
│  └────────┬─────────┘   └────────┬─────────┘                    │
│           │                      │                               │
│  ┌────────▼──────────────────────▼─────────┐                    │
│  │              ALB (Ingress)               │                    │
│  └────────────────────┬─────────────────────┘                    │
│                       │                                          │
│  ┌────────────────────▼─────────────────────┐                    │
│  │           EKS Cluster (K8s 1.30)          │                    │
│  │  ┌───────────┐ ┌──────────┐ ┌──────────┐  │                    │
│  │  │ Node Grp  │ │ Node Grp │ │ Node Grp  │  │                    │
│  │  │ (t3.med)  │ │ (t3.med) │ │ (t3.med)  │  │                    │
│  │  └───────────┘ └──────────┘ └──────────┘  │                    │
│  └────────────────────┬─────────────────────┘                    │
│                       │                                          │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  Private Subnets (3 AZs)                                 │    │
│  │  ┌──────────┐ ┌──────────┐ ┌──────────┐                    │    │
│  │  │  RDS     │ │ElastiCache│ │  S3      │                    │    │
│  │  │ MySQL/PG │ │  Redis    │ │ Buckets  │                    │    │
│  │  └──────────┘ └──────────┘ └──────────┘                    │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  AWS Services (via VPC Endpoints)                         │    │
│  │  ECR | Secrets Manager | CloudWatch | STS | S3            │    │
│  └─────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

## Module Structure

```
infra/terraform/
├── environments/          # Environment-specific configurations
│   ├── dev/               # Development environment
│   ├── qa/                # Quality assurance environment
│   └── prod/              # Production environment
├── modules/               # Reusable Terraform modules
│   ├── network/           # VPC, subnets, SGs, endpoints
│   ├── cluster/           # EKS cluster, node groups, add-ons
│   ├── registry/          # ECR repositories
│   ├── database/          # RDS MySQL & PostgreSQL
│   ├── cache/             # ElastiCache Redis
│   ├── storage/           # S3 buckets
│   ├── secrets/           # AWS Secrets Manager
│   ├── ingress/           # ALB, Route53, ACM, WAF
│   └── observability/     # CloudWatch, X-Ray
├── providers.tf           # Provider configuration
├── versions.tf            # Terraform & provider version requirements
├── variables.tf           # Global variables
├── outputs.tf             # Root outputs
├── modules.tf             # Root module composition
├── backend.tf             # State backend configuration
└── README.md              # This file
```

## Prerequisites

| Tool | Version | Purpose |
|------|---------|---------|
| Terraform | >= 1.6.0 | Infrastructure provisioning |
| AWS CLI | >= 2.0 | AWS authentication & kubeconfig |
| kubectl | >= 1.30 | Kubernetes cluster management |
| Helm | >= 3.0 | Kubernetes package management |

### AWS Credentials

Configure AWS credentials with sufficient permissions:

```bash
aws configure
# OR
export AWS_PROFILE=your-profile
```

Required IAM permissions:
- **Admin access** for initial setup (or a role with `AdministratorAccess`)
- CI/CD roles only need specific permissions per module

## Quick Start

### 1. Initialize Environment

```bash
# Navigate to the environment directory
cd environments/dev

# Initialize Terraform with remote state backend
terraform init -backend-config=backend.hcl

# OR initialize with local state (for testing only)
terraform init
```

### 2. Configure Variables

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your specific values
```

### 3. Validate Configuration

```bash
terraform fmt -recursive
terraform validate
```

### 4. Review Plan

```bash
terraform plan -out=tfplan
```

### 5. Apply Infrastructure

```bash
terraform apply tfplan
```

### 6. Retrieve kubeconfig

```bash
aws eks update-kubeconfig --region ap-south-1 --name $(terraform output -raw cluster_name)
```

## Environment Comparison

| Feature | dev | qa | prod |
|---------|-----|-----|------|
| **VPC CIDR** | 10.0.0.0/16 | 10.1.0.0/16 | 10.2.0.0/16 |
| **Node type** | t3.medium | t3.medium | t3.large |
| **Node min/max** | 1/3 | 2/5 | 3/10 |
| **RDS class** | db.t3.medium | db.t3.large | db.r6g.large |
| **RDS Multi-AZ** | No | Yes | Yes |
| **RDS storage** | 20 GB | 50 GB | 100 GB |
| **Redis type** | cache.t3.micro | cache.t3.small | cache.r6g.large |
| **Redis nodes** | 1 | 1 | 2 (cluster mode) |
| **NAT Gateways** | 1 (single) | 3 (per AZ) | 3 (per AZ) |
| **Backup retention** | 7 days | 14 days | 30 days |
| **Log retention** | 30 days | 60 days | 90 days |
| **Deletion protection** | No | No | Yes |
| **WAF** | No | No | Yes |
| **Final snapshot** | Skipped | Skipped | Taken |

## Module Details

### Network Module
- Creates VPC with public/private subnets across 3 Availability Zones
- Internet Gateway, NAT Gateways, route tables
- VPC Endpoints for S3, ECR (API + DKR), Secrets Manager, CloudWatch Logs, STS
- Security groups: cluster, nodes, database, cache, ALB, VPC endpoints

### Cluster Module (EKS)
- EKS cluster with Kubernetes 1.30
- Managed node groups with auto-scaling and auto-repair
- Control plane logging (API, audit, authenticator, controller manager, scheduler)
- EKS add-ons: VPC CNI, CoreDNS, kube-proxy, AWS EBS CSI Driver
- OIDC provider for IRSA (IAM Roles for Service Accounts)
- Cluster access entries for admin role

### Registry Module (ECR)
- ECR repositories: app, api, worker, sonarqube, nginx
- Lifecycle policies (expire untagged images after 14 days, keep last 10 tagged)
- Image scanning on push (enabled for prod)
- IAM policies for pull (EKS nodes) and push (CI/CD)

### Database Module (RDS)
- **RDS MySQL** (8.0) for application data
- **RDS PostgreSQL** (16.3) for SonarQube
- Storage auto-scaling, encryption at rest (gp3)
- Parameter groups with optimized settings
- Automated backups, maintenance windows

### Cache Module (ElastiCache Redis)
- Redis 7.1 with encryption at rest and in transit
- Auth token for secure access
- Automatic backups with configurable retention
- `allkeys-lru` eviction policy

### Storage Module (S3)
- Buckets: uploads, artifacts, transactions, logs
- Server-side encryption (AES256)
- Lifecycle policies (transition to IA/Glacier, expiry)
- Block public access, versioning (enabled for prod)

### Secrets Module (Secrets Manager)
- Auto-generated secrets for: MySQL admin, PostgreSQL admin, Redis auth, JWT, API key, SonarQube token, storage access
- IAM policy for EKS cluster to read secrets
- 7-day recovery window for accidental deletion

### Ingress Module (ALB, Route53, ACM)
- IAM roles for AWS Load Balancer Controller (IRSA)
- IAM roles for External DNS (IRSA)
- ACM certificate with DNS validation (optional)
- Route53 hosted zone and A records (optional)
- WAFv2 Web ACL with AWS managed rules (prod)

### Observability Module (CloudWatch)
- Log groups: EKS cluster, containers, application, RDS, ALB
- CloudWatch dashboard with metrics widgets
- IAM policy for CloudWatch agent
- X-Ray tracing policy (optional)

## Sensitive Values & Secrets

**NEVER commit real secrets to source control.**

- Use `terraform.tfvars.example` files with placeholder values only
- Real secret values go in `terraform.tfvars` (gitignored)
- Secrets Manager auto-generates credentials for: DB, Redis, JWT, API keys
- Sensitive outputs are marked `sensitive = true` in Terraform
- CI/CD pipelines inject secrets via environment variables or Secrets Manager

## Remote State

State is stored in **S3** with **DynamoDB** locking:

| Environment | S3 Bucket | DynamoDB Table |
|-------------|-----------|----------------|
| dev | `aieb-terraform-state-dev` | `aieb-terraform-state-lock-dev` |
| qa | `aieb-terraform-state-qa` | `aieb-terraform-state-lock-qa` |
| prod | `aieb-terraform-state-prod` | `aieb-terraform-state-lock-prod` |

### Create State Bucket & Lock Table First

```bash
# Create S3 bucket
aws s3api create-bucket \
  --bucket aieb-terraform-state-dev \
  --region ap-south-1 \
  --create-bucket-configuration LocationConstraint=ap-south-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket aieb-terraform-state-dev \
  --versioning-configuration Status=Enabled

# Create DynamoDB table
aws dynamodb create-table \
  --table-name aieb-terraform-state-lock-dev \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region ap-south-1
```

## CI/CD Integration

### GitHub Actions Workflow

```yaml
name: Terraform
on:
  push:
    branches: [main]
    paths: ['infra/terraform/**']
jobs:
  terraform:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: infra/terraform/environments/${{ github.event.inputs.environment || 'dev' }}
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.6.0
      - name: Terraform Init
        run: terraform init -backend-config=backend.hcl
      - name: Terraform Format
        run: terraform fmt -check
      - name: Terraform Validate
        run: terraform validate
      - name: Terraform Plan
        run: terraform plan
      - name: Terraform Apply
        if: github.ref == 'refs/heads/main'
        run: terraform apply -auto-approve
```

### Required CI/CD Permissions

| Action | IAM Policy | Module |
|--------|------------|--------|
| Push images to ECR | `ecr-push-policy` | registry |
| Pull images from ECR | `ecr-pull-policy` | registry |
| Read secrets | `secrets-read-policy` | secrets |
| Plan/apply Terraform | Admin or custom per resource | root |

## Operations

### Common Commands

```bash
# Format code
terraform fmt -recursive

# Initialize
terraform init -backend-config=backend.hcl

# Validate
terraform validate

# Plan
terraform plan -out=tfplan

# Apply
terraform apply tfplan

# Destroy (use with caution!)
terraform plan -destroy -out=tfdestroy
terraform apply tfdestroy
```

### Approval Gates

| Environment | Plan Review | Apply Approval | Notes |
|-------------|-------------|----------------|-------|
| dev | Self-review | Self | Fast iteration |
| qa | Team lead | Team lead | Validate before prod |
| prod | Team lead + Platform | Manager approval | Change window required |

### Rollback Procedure

1. **Identify the previous working state** — use `terraform plan` to compare
2. **Revert code** — create a PR reverting to the previous commit
3. **Review and approve** — follow standard approval gates
4. **Apply** — `terraform plan -out=tfplan && terraform apply tfplan`
5. **Verify** — check all outputs and Kubernetes connectivity

### Destructive Operations

```bash
# Destroy an entire environment
cd environments/dev
terraform plan -destroy -out=tfdestroy
terraform apply tfdestroy

# Remove a specific resource (last resort)
terraform destroy -target=module.database.aws_db_instance.mysql[0]
```

## Outputs

| Output | Description | Sensitive |
|--------|-------------|-----------|
| `cluster_name` | EKS cluster name | No |
| `cluster_endpoint` | EKS API endpoint | Yes |
| `kubeconfig_command` | Command to get kubeconfig | No |
| `ecr_repository_urls` | ECR repo URLs | No |
| `rds_mysql_endpoint` | MySQL endpoint | Yes |
| `rds_postgresql_endpoint` | PostgreSQL endpoint | Yes |
| `redis_endpoint` | Redis endpoint | Yes |
| `s3_bucket_names` | S3 bucket names | No |
| `secret_arns` | Secrets Manager ARNs | Yes |
| `app_url` | Application URL | No |

## Risk Mitigation

| Risk | Mitigation |
|------|-----------|
| State file corruption | S3 versioning + DynamoDB locking |
| Accidental resource deletion | Deletion protection on prod RDS + `terraform plan` review |
| Security breach | No secrets in code, VPC endpoints, encryption at rest/transit |
| High costs | Cost tags, lifecycle policies, `single_nat_gateway` in dev |
| Configuration drift | `terraform plan` in CI/CD, state locking |

## Troubleshooting

### Common Issues

| Issue | Solution |
|-------|----------|
| `Error: No valid credential sources found` | Run `aws configure` or set `AWS_PROFILE` |
| `Error: AccessDenied: bucket does not exist` | Create the S3 state bucket manually first |
| `Error: InvalidParameterException: cluster already exists` | Import existing cluster: `terraform import` |
| `Error: Kubernetes cluster unreachable` | Run `aws eks update-kubeconfig` and verify VPC/subnet config |

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-infra`)
3. Make changes to Terraform modules or environment configs
4. Run `terraform fmt -recursive` and `terraform validate`
5. Test with `terraform plan` in the dev environment
6. Submit a PR with a description of changes

## License

This project is part of the AI Engineering Buddy application. See the main project LICENSE file.