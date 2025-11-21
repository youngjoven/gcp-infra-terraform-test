variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "network_name" {
  description = "Name of the VPC network"
  type        = string
}

variable "internal_ip_ranges" {
  description = "Internal IP ranges for VPC communication"
  type        = list(string)
}

variable "authorized_networks" {
  description = "List of authorized CIDR blocks that can access GKE API server and SSH to nodes"
  type        = list(string)
  default     = []
}
