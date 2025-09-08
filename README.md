# AWS DevOps CI/CD Infrastructure Project

This project creates a complete AWS DevOps CI/CD infrastructure using Terraform with modular design. It includes EKS cluster, Jenkins for CI, ArgoCD for CD, ECR container registry, VPC networking, and optional S3 backend for state management.

## Project Structure

```
├── main.tf                  # Main configuration file connecting all modules
├── backend.tf               # S3 backend configuration for state management (commented out)
├── variables.tf             # Global variables including GitHub credentials
├── outputs.tf               # Global outputs from all modules
├── Jenkinsfile              # Jenkins CI pipeline configuration
│
├── modules/                 # Directory containing all modules
│   ├── s3-backend/          # Module for S3 and DynamoDB (optional)
│   │   ├── s3.tf            # S3 bucket creation
│   │   ├── dynamodb.tf      # DynamoDB table creation
│   │   ├── variables.tf     # Variables for S3 backend
│   │   └── outputs.tf       # Outputs for S3 and DynamoDB
│   │
│   ├── vpc/                 # Module for VPC networking
│   │   ├── vpc.tf           # VPC, subnets, Internet Gateway creation
│   │   ├── routes.tf        # Route tables configuration
│   │   ├── variables.tf     # Variables for VPC
│   │   └── outputs.tf       # VPC outputs
│   │
│   ├── ecr/                 # Module for ECR
│   │   ├── ecr.tf           # ECR repository creation
│   │   ├── variables.tf     # Variables for ECR
│   │   └── outputs.tf       # ECR repository URL output
│   │
│   ├── eks/                 # Module for EKS cluster
│   │   ├── eks.tf           # EKS cluster creation
│   │   ├── node.tf          # EKS worker nodes
│   │   ├── aws_ebs_csi_driver.tf # EBS CSI driver
│   │   ├── variables.tf     # Variables for EKS
│   │   └── outputs.tf       # EKS cluster outputs
│   │
│   ├── jenkins/             # Module for Jenkins CI
│   │   ├── jenkins.tf       # Jenkins Helm deployment
│   │   ├── values.yaml      # Jenkins Helm values
│   │   ├── variables.tf     # Variables for Jenkins
│   │   └── outputs.tf       # Jenkins outputs
│   │
│   └── argo_cd/             # Module for ArgoCD
│       ├── argo_cd.tf       # ArgoCD Helm deployment
│       ├── values.yaml      # ArgoCD Helm values
│       ├── variables.tf     # Variables for ArgoCD
│       └── outputs.tf       # ArgoCD outputs
│
├── charts/                  # Helm charts directory
│   └── django-app/          # Django application chart
│       ├── Chart.yaml       # Chart metadata
│       └── values.yaml      # Chart values
│
└── README.md                # Project documentation
```

## Prerequisites

- **AWS CLI** configured with appropriate credentials
- **Terraform** >= 1.0 installed
- **kubectl** for Kubernetes cluster management
- **helm** for Helm chart deployments
- **AWS account** with necessary permissions for EKS, ECR, VPC, IAM
- **GitHub Personal Access Token** for Jenkins integration
- **Docker** (optional, for local testing)

## Quick Start

### 1. Set up GitHub credentials
Create a `terraform.tfvars` file with your GitHub credentials:
```hcl
github_pat      = "your-github-personal-access-token"
github_user     = "your-github-username"
github_repo_url = "https://github.com/your-username/your-repo"
```

### 2. Initialize Terraform
```bash
terraform init
```

### 3. Plan the deployment
```bash
terraform plan
```

### 4. Apply the configuration
```bash
terraform apply
```

### 5. Configure kubectl
```bash
aws eks update-kubeconfig --region us-east-1 --name eks-cluster-msolonin
```

### 6. Access Jenkins
```bash
# Get Jenkins admin password
kubectl get secret --namespace jenkins jenkins -o jsonpath="{.data.jenkins-admin-password}" | base64 --decode

# Port forward to access Jenkins UI
kubectl port-forward --namespace jenkins svc/jenkins 8080:8080
```

### 7. Access ArgoCD
```bash
# Get ArgoCD admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Port forward to access ArgoCD UI
kubectl port-forward svc/argocd-server -n argocd 8081:443
```

### 8. Destroy resources (when needed)
```bash
terraform destroy
```

## Modules Description

### s3-backend Module (Optional)
Creates S3 bucket for Terraform state storage and DynamoDB table for state locking:
- **S3 Bucket**: Stores Terraform state files with versioning enabled
- **DynamoDB Table**: Provides state locking mechanism
- **Security**: Bucket encryption and public access blocking enabled
- **Note**: Currently commented out in main.tf

### vpc Module
Creates complete VPC networking infrastructure:
- **VPC**: Main virtual private cloud with DNS support
- **Public Subnets**: 3 subnets across different AZs with internet access
- **Private Subnets**: 3 subnets for internal resources
- **Internet Gateway**: Provides internet access for public subnets
- **NAT Gateways**: Enable internet access for private subnets
- **Route Tables**: Proper routing configuration for all subnets

### ecr Module
Creates Elastic Container Registry:
- **ECR Repository**: Container image storage with scan-on-push enabled
- **Lifecycle Policy**: Automatically manages image retention
- **Security**: Image vulnerability scanning enabled

### eks Module
Creates Amazon EKS cluster with worker nodes:
- **EKS Cluster**: Managed Kubernetes cluster with API access
- **Worker Nodes**: Auto-scaling group of EC2 instances
- **IAM Roles**: Proper permissions for cluster and nodes
- **OIDC Provider**: For service account authentication
- **EBS CSI Driver**: For persistent volume support

### jenkins Module
Deploys Jenkins CI server on EKS:
- **Helm Deployment**: Jenkins installed via Helm chart
- **Service Account**: With ECR push permissions
- **Storage Class**: EBS-backed persistent storage
- **IAM Integration**: IRSA for AWS service access
- **Kaniko Support**: For building Docker images in Kubernetes

### argo_cd Module
Deploys ArgoCD for GitOps continuous delivery:
- **Helm Deployment**: ArgoCD installed via Helm chart
- **Admin Access**: Initial admin password generation
- **Application Management**: GitOps-based deployments
- **Custom Applications**: Support for additional Helm charts

### rds Module
Creates AWS RDS database instances with support for both standard RDS and Aurora clusters:
- **Standard RDS**: Single instance PostgreSQL/MySQL databases
- **Aurora Cluster**: High-availability cluster with writer and reader instances
- **Security Groups**: Automatic security group creation with VPC integration
- **Subnet Groups**: Database subnet group for private network placement
- **Parameter Groups**: Custom database parameter configuration
- **Backup & Recovery**: Configurable backup retention and snapshot options

## Configuration

The project uses the following default values:
- **Region**: us-east-1
- **EKS Cluster Name**: eks-cluster-msolonin
- **VPC Name**: vpc-msolonin
- **VPC CIDR**: 10.0.0.0/16
- **Public Subnets**: 10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24
- **Private Subnets**: 10.0.4.0/24, 10.0.5.0/24, 10.0.6.0/24
- **Availability Zones**: us-east-1a, us-east-1b, us-east-1c
- **Instance Type**: t3.medium
- **ECR Repository**: ecr-repo-18062025214500

### Required Variables
You must provide these variables in `terraform.tfvars`:
```hcl
github_pat      = "your-github-personal-access-token"
github_user     = "your-github-username"
github_repo_url = "https://github.com/your-username/your-repo"
```

## RDS Module Usage

### Basic Usage Example
```hcl
module "rds" {
  source = "./modules/rds"
  
  # Required variables
  name                = "my-database"
  db_name            = "myapp"
  username           = "dbadmin"
  password           = "secure-password-123"
  vpc_id             = module.vpc.vpc_id
  subnet_private_ids = module.vpc.private_subnet_ids
  subnet_public_ids  = module.vpc.public_subnet_ids
  vpc_cidr_block     = "10.0.0.0/16"
  
  # Optional: Use Aurora cluster instead of standard RDS
  use_aurora = false
  
  # Database configuration
  engine         = "postgres"
  engine_version = "14.7"
  instance_class = "db.t3.medium"
  
  # Storage and availability
  allocated_storage = 20
  multi_az         = false
  publicly_accessible = false
  
  # Backup configuration
  backup_retention_period = "7"
  
  tags = {
    Environment = "production"
    Project     = "myapp"
  }
}
```

### Aurora Cluster Example
```hcl
module "rds_aurora" {
  source = "./modules/rds"
  
  name                = "my-aurora-cluster"
  db_name            = "myapp"
  username           = "dbadmin"
  password           = "secure-password-123"
  vpc_id             = module.vpc.vpc_id
  subnet_private_ids = module.vpc.private_subnet_ids
  subnet_public_ids  = module.vpc.public_subnet_ids
  vpc_cidr_block     = "10.0.0.0/16"
  
  # Enable Aurora cluster
  use_aurora = true
  
  # Aurora-specific configuration
  engine_cluster         = "aurora-postgresql"
  engine_version_cluster = "15.3"
  aurora_replica_count   = 2
  
  # Instance configuration
  instance_class = "db.r6g.large"
  
  # Parameter group configuration
  parameter_group_family_aurora = "aurora-postgresql15"
  
  backup_retention_period = "14"
  
  tags = {
    Environment = "production"
    Project     = "myapp"
    Type        = "aurora"
  }
}
```

### RDS Module Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `name` | string | - | **Required.** Name of the RDS instance or Aurora cluster |
| `db_name` | string | - | **Required.** Name of the database to create |
| `username` | string | - | **Required.** Master username for the database |
| `password` | string | - | **Required.** Master password for the database (sensitive) |
| `vpc_id` | string | - | **Required.** VPC ID where the database will be created |
| `subnet_private_ids` | list(string) | - | **Required.** List of private subnet IDs for database placement |
| `subnet_public_ids` | list(string) | - | **Required.** List of public subnet IDs |
| `vpc_cidr_block` | string | - | **Required.** CIDR block of the VPC |
| `use_aurora` | bool | false | Whether to create Aurora cluster instead of standard RDS |
| `engine` | string | "postgres" | Database engine for standard RDS (postgres, mysql, etc.) |
| `engine_cluster` | string | "aurora-postgresql" | Database engine for Aurora cluster |
| `engine_version` | string | "14.7" | Engine version for standard RDS |
| `engine_version_cluster` | string | "15.3" | Engine version for Aurora cluster |
| `instance_class` | string | "db.t3.medium" | Instance class for database instances |
| `allocated_storage` | number | 20 | Storage size in GB (standard RDS only) |
| `aurora_replica_count` | number | 1 | Number of Aurora read replicas |
| `aurora_instance_count` | number | 2 | Total Aurora instances (1 primary + replicas) |
| `publicly_accessible` | bool | false | Whether database is publicly accessible |
| `multi_az` | bool | false | Enable Multi-AZ deployment for high availability |
| `backup_retention_period` | string | "" | Backup retention period in days |
| `parameter_group_family_rds` | string | "postgres15" | Parameter group family for standard RDS |
| `parameter_group_family_aurora` | string | "aurora-postgresql15" | Parameter group family for Aurora |
| `parameters` | map(string) | {} | Custom database parameters |
| `tags` | map(string) | {} | Tags to apply to all resources |

### Changing Database Configuration

#### Change Database Engine
To switch between different database engines:

**PostgreSQL to MySQL (Standard RDS):**
```hcl
engine                      = "mysql"
engine_version             = "8.0.35"
parameter_group_family_rds = "mysql8.0"
```

**PostgreSQL to MySQL (Aurora):**
```hcl
engine_cluster                = "aurora-mysql"
engine_version_cluster        = "8.0.mysql_aurora.3.02.0"
parameter_group_family_aurora = "aurora-mysql8.0"
```

## Important Notes

1. **Backend Configuration**: The S3 backend in `backend.tf` is currently commented out. Uncomment and configure if you want remote state storage
2. **S3 Backend Module**: The s3-backend module is commented out in `main.tf`. Uncomment if you need it
3. **GitHub Credentials**: Required for Jenkins to push to your repository
4. **Costs**: EKS cluster, NAT Gateways, and EC2 instances incur charges
5. **Security**: Jenkins service account has ECR push permissions via IRSA
6. **Helm Charts**: The django-app chart files are currently empty and need to be populated

## CI/CD Pipeline

The project includes a complete CI/CD pipeline:

### Jenkins Pipeline (`Jenkinsfile`)
- **Build Stage**: Uses Kaniko to build Docker images
- **Push Stage**: Pushes images to ECR
- **GitOps Stage**: Updates Helm chart values in Git repository
- **Kubernetes Integration**: Runs on EKS using Kubernetes agents

### ArgoCD GitOps
- **Continuous Delivery**: Monitors Git repository for changes
- **Automatic Sync**: Deploys applications based on Helm charts
- **Rollback Support**: Easy rollback to previous versions

## Outputs

After successful deployment, you'll get:

### Infrastructure
- **VPC ID** and subnet IDs
- **ECR repository URL** and ARN
- **EKS cluster endpoint** and name
- **OIDC provider** ARN and URL

### CI/CD Tools
- **Jenkins release name** and namespace
- **ArgoCD namespace** and server service
- **ArgoCD admin password** (initial)

### Optional (if s3-backend enabled)
- **S3 bucket name** and ARN
- **DynamoDB table name** and ARN

## Troubleshooting

### Common Issues

1. **EKS Access Denied**
   ```bash
   aws eks update-kubeconfig --region us-east-1 --name eks-cluster-msolonin
   ```

2. **Jenkins Pod Pending**
   - Check if EBS CSI driver is installed
   - Verify storage class is available

3. **ArgoCD Login Issues**
   - Get admin password: `kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d`
   - Username is `admin`

4. **GitHub Integration**
   - Ensure GitHub PAT has repository write permissions
   - Check Jenkins credentials configuration

## Next Steps

1. **Populate Helm Charts**: Add your application manifests to `charts/django-app/`
2. **Configure ArgoCD Applications**: Set up GitOps applications
3. **Customize Jenkins Jobs**: Modify the Jenkinsfile for your specific needs
4. **Set up Monitoring**: Consider adding Prometheus and Grafana
5. **Security Hardening**: Review IAM policies and network security groups
