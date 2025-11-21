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

# GCS Bucket for Terraform State
resource "google_storage_bucket" "terraform_state" {
  name          = "gke-terraform-state-${var.project_id}"
  location      = var.region
  force_destroy = false

  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      num_newer_versions = 3
    }
    action {
      type = "Delete"
    }
  }

  labels = {
    purpose = "terraform-state"
    managed = "terraform"
  }
}

# Enable versioning for state recovery
output "bucket_name" {
  value       = google_storage_bucket.terraform_state.name
  description = "GCS bucket name for Terraform state"
}

output "bucket_url" {
  value       = google_storage_bucket.terraform_state.url
  description = "GCS bucket URL"
}
