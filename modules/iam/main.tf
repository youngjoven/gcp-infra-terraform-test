# Service Account for GKE Nodes
resource "google_service_account" "gke_nodes" {
  account_id   = var.node_sa_name
  display_name = "GKE Node Pool Service Account"
  description  = "Service Account for GKE worker nodes with minimum required permissions"
  project      = var.project_id
}

# Minimum required IAM roles for GKE nodes
resource "google_project_iam_member" "gke_nodes_log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

resource "google_project_iam_member" "gke_nodes_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

resource "google_project_iam_member" "gke_nodes_monitoring_viewer" {
  project = var.project_id
  role    = "roles/monitoring.viewer"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

# Allow nodes to pull images from Artifact Registry / Container Registry
resource "google_project_iam_member" "gke_nodes_artifact_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

# Optional: Workload Identity bindings will be created per-namespace as needed
# This is a placeholder showing the pattern for Workload Identity setup
# Actual workload identity bindings should be created after cluster deployment
