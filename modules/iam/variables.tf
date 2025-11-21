variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "node_sa_name" {
  description = "Service Account name for GKE nodes"
  type        = string
  default     = "gke-node-sa"
}
