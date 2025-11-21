terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# IAM Module - Create service accounts first
module "iam" {
  source = "../../modules/iam"

  project_id   = var.project_id
  node_sa_name = var.node_sa_name
}

# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  network_name = var.network_name
  region       = var.region
  subnets      = var.subnets
}

# Firewall Module
module "firewall" {
  source = "../../modules/firewall"

  project_id          = var.project_id
  network_name        = module.vpc.network_name
  internal_ip_ranges  = var.internal_ip_ranges
  authorized_networks = var.authorized_networks

  depends_on = [module.vpc]
}

# GKE Cluster Module
module "gke_cluster" {
  source = "../../modules/gke-cluster"

  project_id            = var.project_id
  cluster_name          = var.cluster_name
  region                = var.region
  gke_version           = var.gke_version
  network_self_link     = module.vpc.network_self_link
  subnetwork_self_link  = module.vpc.subnets[var.primary_subnet_key].self_link
  pods_range_name       = module.vpc.subnets[var.primary_subnet_key].pods_range_name
  services_range_name   = module.vpc.subnets[var.primary_subnet_key].services_range_name
  master_ipv4_cidr_block = var.master_ipv4_cidr_block
  authorized_networks   = var.authorized_networks
  release_channel       = var.release_channel
  enable_network_policy = var.enable_network_policy
  labels                = var.labels

  depends_on = [module.vpc, module.firewall]
}

# GKE Node Pool Module
module "gke_nodepool" {
  source = "../../modules/gke-nodepool"

  project_id            = var.project_id
  node_pool_name        = var.node_pool_name
  region                = var.region
  cluster_name          = module.gke_cluster.cluster_name
  machine_type          = var.machine_type
  disk_size_gb          = var.disk_size_gb
  disk_type             = var.disk_type
  initial_node_count    = var.initial_node_count
  min_node_count        = var.min_node_count
  max_node_count        = var.max_node_count
  service_account_email = module.iam.node_service_account_email
  network_tags          = var.network_tags
  labels                = var.labels

  depends_on = [module.gke_cluster]
}
