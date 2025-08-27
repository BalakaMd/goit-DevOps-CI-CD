# AWS Terraform Infrastructure Project

This project creates AWS infrastructure using Terraform with modular design. It includes S3 backend for state management, VPC networking, and ECR container registry.

## Project Structure

```
├── main.tf                  # Main configuration file connecting all modules
├── backend.tf               # S3 backend configuration for state management
├── outputs.tf               # Global outputs from all modules
│
├── modules/                 # Directory containing all modules
│   │
│   ├── s3-backend/          # Module for S3 and DynamoDB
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
│   └── ecr/                 # Module for ECR
│       ├── ecr.tf           # ECR repository creation
│       ├── variables.tf     # Variables for ECR
│       └── outputs.tf       # ECR repository URL output
│
└── README.md                # Project documentation
```

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.0 installed
- AWS account with necessary permissions

## Quick Start

### 1. Initialize Terraform
```bash
terraform init
```

### 2. Plan the deployment
```bash
terraform plan
```

### 3. Apply the configuration
```bash
terraform apply
```

### 4. Destroy resources (when needed)
```bash
terraform destroy
```

## Modules Description

### s3-backend Module
Creates S3 bucket for Terraform state storage and DynamoDB table for state locking:
- **S3 Bucket**: Stores Terraform state files with versioning enabled
- **DynamoDB Table**: Provides state locking mechanism
- **Security**: Bucket encryption and public access blocking enabled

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

## Configuration

The project uses the following default values:
- **Region**: us-west-2
- **VPC CIDR**: 10.0.0.0/16
- **Public Subnets**: 10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24
- **Private Subnets**: 10.0.4.0/24, 10.0.5.0/24, 10.0.6.0/24
- **Availability Zones**: us-west-2a, us-west-2b, us-west-2c

## Important Notes

1. **First Run**: Comment out the backend configuration in `backend.tf` for the first run to create S3 and DynamoDB resources
2. **State Migration**: After creating backend resources, uncomment `backend.tf` and run `terraform init` to migrate state to S3
3. **Costs**: NAT Gateways incur charges - consider using a single NAT Gateway for cost optimization in development environments

## Outputs

After successful deployment, you'll get:
- S3 bucket name and ARN
- DynamoDB table name and ARN  
- VPC ID and subnet IDs
- ECR repository URL
