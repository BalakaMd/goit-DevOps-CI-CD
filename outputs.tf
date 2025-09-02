#-------------Backend-----------------
#output "s3_bucket_name" {
#  description = "Name of the S3 bucket for Terraform state"
#  value       = module.s3_backend.s3_bucket_name
#}
#
#output "s3_bucket_url" {
#  description = "URL S3-бакета для стейтів"
#  value       = module.s3_backend.s3_bucket_url
#}
#
#output "dynamodb_table_name" {
#  description = "Name of the DynamoDB table for state locking"
#  value       = module.s3_backend.dynamodb_table_name
#}
#-------------VPC-----------------
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}
output "public_subnets" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnets
}
output "private_subnets" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnets
}

output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = module.ecr.repository_url
}
output "ecr_repository_arn" {
  description = "ARN створеного репозиторію."
  value       = module.ecr.repository_arn
}
#-------------EKS-----------------
output "eks_cluster_endpoint" {
  description = "EKS API endpoint for connecting to the cluster"
  value       = module.eks.eks_cluster_endpoint
}
output "eks_cluster_name" {
  description = "Name of the EKS cluster"
  value       = module.eks.eks_cluster_name
}
output "eks_node_role_arn" {
  description = "IAM role ARN for EKS Worker Nodes"
  value       = module.eks.eks_node_role_arn
}
output "oidc_provider_arn" {
  description = "OIDC Provider ARN"
  value       = module.eks.oidc_provider_arn
}
output "oidc_provider_url" {
  description = "OIDC Provider URL"
  value       = module.eks.oidc_provider_url
}
#-------------Jenkins-----------------
output "jenkins_release" {
  description = "Jenkins release name"
  value       = module.jenkins.jenkins_release_name
}
output "jenkins_namespace" {
  description = "Jenkins namespace"
  value       = module.jenkins.jenkins_namespace
}
#-------------ArgoCD-----------------
output "argocd_namespace" {
  description = "ArgoCD namespace"
  value       = module.argo_cd.namespace
}
output "argocd_server_service" {
  description = "ArgoCD server service"
  value       = module.argo_cd.argo_cd_server_service
}
output "argocd_admin_password" {
  description = "Initial admin password"
  value       = module.argo_cd.admin_password
}
