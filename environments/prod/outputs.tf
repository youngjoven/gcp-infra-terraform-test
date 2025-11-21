# VPC Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.network_id
}

output "vpc_name" {
  description = "VPC name"
  value       = module.vpc.network_name
}

output "subnets" {
  description = "Subnet details"
  value       = module.vpc.subnets
}

# GKE Cluster Outputs
output "cluster_name" {
  description = "GKE cluster name"
  value       = module.gke_cluster.cluster_name
}

output "cluster_endpoint" {
  description = "GKE cluster endpoint"
  value       = module.gke_cluster.cluster_endpoint
  sensitive   = true
}

output "cluster_location" {
  description = "GKE cluster location"
  value       = module.gke_cluster.cluster_location
}

output "cluster_master_version" {
  description = "GKE master version"
  value       = module.gke_cluster.cluster_master_version
}

# Node Pool Outputs
output "node_pool_name" {
  description = "Node pool name"
  value       = module.gke_nodepool.node_pool_name
}

# IAM Outputs
output "node_service_account_email" {
  description = "Node service account email"
  value       = module.iam.node_service_account_email
}

# kubectl config command
output "kubectl_config_command" {
  description = "Command to configure kubectl"
  value       = "gcloud container clusters get-credentials ${module.gke_cluster.cluster_name} --region ${var.region} --project ${var.project_id}"
}
