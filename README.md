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

## How to Use This Infrastructure

### How to Apply Terraform

1. **Initialize Terraform workspace**:
   ```bash
   terraform init
   ```

2. **Create terraform.tfvars file** with your GitHub credentials:
   ```hcl
   github_pat      = "your-github-personal-access-token"
   github_user     = "your-github-username"
   github_repo_url = "https://github.com/your-username/your-repo"
   ```

3. **Plan and apply infrastructure**:
   ```bash
   terraform plan
   terraform apply
   ```

4. **Configure kubectl** to access the EKS cluster:
   ```bash
   aws eks update-kubeconfig --region us-east-1 --name eks-cluster-msolonin
   ```

### How to Check Jenkins Jobs

1. **Access Jenkins UI**:
   ```bash
   # Get Jenkins admin password
   kubectl get secret --namespace jenkins jenkins -o jsonpath="{.data.jenkins-admin-password}" | base64 --decode
   
   # Port forward to access Jenkins UI
   kubectl port-forward --namespace jenkins svc/jenkins 8080:8080
   ```

2. **Open Jenkins** in browser at `http://localhost:8080`
   - Username: `admin`
   - Password: (from step 1)

3. **Monitor job execution**:
   - View job status in Jenkins dashboard
   - Check build logs for detailed information
   - Monitor pipeline stages: Build → Push to ECR → Update Git repository

### How to View Results in Argo CD

1. **Access ArgoCD UI**:
   ```bash
   # Get ArgoCD admin password
   kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
   
   # Port forward to access ArgoCD UI
   kubectl port-forward svc/argocd-server -n argocd 8081:443
   ```

2. **Open ArgoCD** in browser at `https://localhost:8081`
   - Username: `admin`
   - Password: (from step 1)

3. **Monitor deployments**:
   - View application status and health
   - Check sync status with Git repository
   - Monitor deployment history and rollbacks
   - View Kubernetes resources deployed by ArgoCD

## Next Steps

1. **Populate Helm Charts**: Add your application manifests to `charts/django-app/`
2. **Configure ArgoCD Applications**: Set up GitOps applications
3. **Customize Jenkins Jobs**: Modify the Jenkinsfile for your specific needs
4. **Set up Monitoring**: Consider adding Prometheus and Grafana
5. **Security Hardening**: Review IAM policies and network security groups
