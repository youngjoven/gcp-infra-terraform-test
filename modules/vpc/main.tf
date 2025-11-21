# VPC Network
resource "google_compute_network" "vpc" {
  name                    = var.network_name
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  description             = "VPC for GKE cluster"
}

# Primary Subnets for GKE Nodes (Private)
resource "google_compute_subnetwork" "subnet" {
  for_each = var.subnets

  name          = each.value.name
  ip_cidr_range = each.value.ip_cidr_range
  region        = var.region
  network       = google_compute_network.vpc.id

  # Secondary IP ranges for GKE Pods and Services
  secondary_ip_range {
    range_name    = "${each.value.name}-pods"
    ip_cidr_range = each.value.pods_cidr_range
  }

  secondary_ip_range {
    range_name    = "${each.value.name}-services"
    ip_cidr_range = each.value.services_cidr_range
  }

  # Enable private Google access for nodes without external IPs
  private_ip_google_access = true

  description = "Subnet for GKE nodes in ${each.key}"
}

# Cloud Router for Cloud NAT
resource "google_compute_router" "router" {
  name    = "${var.network_name}-router"
  region  = var.region
  network = google_compute_network.vpc.id

  description = "Router for Cloud NAT"
}

# Cloud NAT for outbound internet access from private nodes
resource "google_compute_router_nat" "nat" {
  name   = "${var.network_name}-nat"
  router = google_compute_router.router.name
  region = var.region

  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
