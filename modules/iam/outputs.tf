output "node_service_account_email" {
  description = "Email of the GKE node service account"
  value       = google_service_account.gke_nodes.email
}

output "node_service_account_id" {
  description = "ID of the GKE node service account"
  value       = google_service_account.gke_nodes.id
}

output "node_service_account_name" {
  description = "Name of the GKE node service account"
  value       = google_service_account.gke_nodes.name
}
