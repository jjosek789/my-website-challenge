terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Generate a random string to ensure the bucket name is globally unique
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# Create the GCS bucket configured for static website hosting
resource "google_storage_bucket" "website_bucket" {
  name          = "static-web-${random_id.bucket_suffix.hex}"
  location      = var.region
  force_destroy = true # Allows easy cleanup for this challenge

  uniform_bucket_level_access = true

  website {
    main_page_suffix = "index.html"
    not_found_page   = "index.html"
  }
}

# Upload the HTML file to the bucket
resource "google_storage_bucket_object" "index_page" {
  name         = "index.html"
  bucket       = google_storage_bucket.website_bucket.name
  source       = "${path.module}/../src/index.html"
  content_type = "text/html"
}

# Make the bucket publicly readable
resource "google_storage_bucket_iam_binding" "public_read" {
  bucket = google_storage_bucket.website_bucket.name
  role   = "roles/storage.objectViewer"

  members = [
    "allUsers",
  ]
}