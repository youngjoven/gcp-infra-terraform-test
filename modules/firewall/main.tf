# Allow internal communication within VPC
resource "google_compute_firewall" "allow_internal" {
  name    = "${var.network_name}-allow-internal"
  network = var.network_name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = var.internal_ip_ranges
  priority      = 1000

  description = "Allow internal communication within VPC"
}

# Allow SSH from authorized networks (optional, for debugging)
resource "google_compute_firewall" "allow_ssh" {
  count = length(var.authorized_networks) > 0 ? 1 : 0

  name    = "${var.network_name}-allow-ssh"
  network = var.network_name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.authorized_networks
  target_tags   = ["gke-node"]
  priority      = 1000

  description = "Allow SSH from authorized networks"
}

# Allow health checks from Google Cloud health check ranges
resource "google_compute_firewall" "allow_health_checks" {
  name    = "${var.network_name}-allow-health-checks"
  network = var.network_name
  project = var.project_id

  allow {
    protocol = "tcp"
  }

  # Google Cloud health check IP ranges
  source_ranges = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]

  target_tags = ["gke-node"]
  priority    = 1000

  description = "Allow health checks from Google Cloud Load Balancers"
}
