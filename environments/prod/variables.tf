# Project Configuration
variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "asia-northeast3"
}

# Network Configuration
variable "network_name" {
  description = "Name of the VPC network"
  type        = string
  default     = "gke-vpc"
}

variable "subnets" {
  description = "Map of subnets to create"
  type = map(object({
    name                 = string
    ip_cidr_range        = string
    pods_cidr_range      = string
    services_cidr_range  = string
  }))
}

variable "primary_subnet_key" {
  description = "Key of the primary subnet to use for GKE"
  type        = string
  default     = "subnet-a"
}

variable "internal_ip_ranges" {
  description = "Internal IP ranges for VPC communication"
  type        = list(string)
}

variable "authorized_networks" {
  description = "List of authorized CIDR blocks that can access GKE API server"
  type        = list(string)
}

# GKE Cluster Configuration
variable "cluster_name" {
  description = "Name of the GKE cluster"
  type        = string
  default     = "gke-cluster"
}

variable "gke_version" {
  description = "GKE Kubernetes version"
  type        = string
  default     = "1.31"
}

variable "master_ipv4_cidr_block" {
  description = "CIDR block for GKE master nodes"
  type        = string
  default     = "172.16.0.0/28"
}

variable "release_channel" {
  description = "GKE release channel"
  type        = string
  default     = "REGULAR"
}

variable "enable_network_policy" {
  description = "Enable network policy"
  type        = bool
  default     = false
}

# Node Pool Configuration
variable "node_pool_name" {
  description = "Name of the node pool"
  type        = string
  default     = "primary-node-pool"
}

variable "machine_type" {
  description = "Machine type for nodes"
  type        = string
  default     = "e2-medium"
}

variable "disk_size_gb" {
  description = "Disk size in GB"
  type        = number
  default     = 50
}

variable "disk_type" {
  description = "Disk type"
  type        = string
  default     = "pd-balanced"
}

variable "initial_node_count" {
  description = "Initial number of nodes per zone"
  type        = number
  default     = 1
}

variable "min_node_count" {
  description = "Minimum number of nodes per zone"
  type        = number
  default     = 1
}

variable "max_node_count" {
  description = "Maximum number of nodes per zone"
  type        = number
  default     = 1
}

variable "network_tags" {
  description = "Network tags for nodes"
  type        = list(string)
  default     = ["gke-node"]
}

# IAM Configuration
variable "node_sa_name" {
  description = "Service account name for nodes"
  type        = string
  default     = "gke-node-sa"
}

# Labels
variable "labels" {
  description = "Labels to apply to resources"
  type        = map(string)
  default = {
    environment = "production"
    managed-by  = "terraform"
  }
}
