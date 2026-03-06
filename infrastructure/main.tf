terraform {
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

locals {
  domain     = "jovaljose.info"
  www_domain = "www.jovaljose.info"
}

# 1. Reference EXISTING DNS Zone
data "google_dns_managed_zone" "public_zone" {
  name = "jovaljose-info"
}

# 2. Create the GCS Bucket
resource "google_storage_bucket" "website_bucket" {
  name          = "jovaljose-website-backend-bucket"
  location      = var.region
  force_destroy = true
  uniform_bucket_level_access = true

  website {
    main_page_suffix = "index.html"
    not_found_page   = "index.html"
  }
}

# 3. Upload the HTML file
resource "google_storage_bucket_object" "index_page" {
  name         = "index.html"
  bucket       = google_storage_bucket.website_bucket.name
  content_type = "text/html"
  content      = file("${path.module}/../src/index.html")
  # Calculates the MD5 hash of the local file and reuploads the file to bucket
  detect_md5hash = filemd5("${path.module}/../src/index.html")
}

# 4. Make the bucket publicly readable
resource "google_storage_bucket_iam_binding" "public_read" {
  bucket = google_storage_bucket.website_bucket.name
  role   = "roles/storage.objectViewer"
  members = ["allUsers"]
}

# =========================================================
# THE LOAD BALANCER & TLS UPGRADE
# =========================================================

# 5. Reserve a Global Static IP for the Load Balancer
resource "google_compute_global_address" "website_ip" {
  name = "website-lb-ip"
}

# 6. Create a Google managed SSL Certificate for BOTH domains
resource "google_compute_managed_ssl_certificate" "website_cert" {
  name = "website-apex-cert"
  managed {
    domains = [local.domain, local.www_domain]
  }
}

# 7. Create a Backend Bucket to connect the LB to GCS
resource "google_compute_backend_bucket" "website_backend" {
  name        = "website-backend"
  description = "Contains the static website files"
  bucket_name = google_storage_bucket.website_bucket.name
  enable_cdn  = true
}

# 8. Create the URL Map to route requests to the Backend Bucket
resource "google_compute_url_map" "website_url_map" {
  name            = "website-url-map"
  default_service = google_compute_backend_bucket.website_backend.id
}

# 9. Create the Target HTTPS Proxy
resource "google_compute_target_https_proxy" "website_proxy" {
  name             = "website-https-proxy"
  url_map          = google_compute_url_map.website_url_map.id
  ssl_certificates = [google_compute_managed_ssl_certificate.website_cert.id]
}

# 10. Create the Global Forwarding Rule (The frontend of the LB listening on 443)
resource "google_compute_global_forwarding_rule" "website_forwarding_rule" {
  name                  = "website-https-forwarding-rule"
  target                = google_compute_target_https_proxy.website_proxy.id
  port_range            = "443"
  ip_address            = google_compute_global_address.website_ip.address
  load_balancing_scheme = "EXTERNAL"
}

# =========================================================
# CLOUD DNS RECORDS
# =========================================================

# 11. Create the DNS 'A' Record for the Apex Domain
resource "google_dns_record_set" "apex_a_record" {
  name         = "${local.domain}."
  managed_zone = data.google_dns_managed_zone.public_zone.name
  type         = "A"
  ttl          = 300
  rrdatas      = [google_compute_global_address.website_ip.address]
}

# 12. Create the DNS 'A' Record for the WWW Subdomain
resource "google_dns_record_set" "www_a_record" {
  name         = "${local.www_domain}."
  managed_zone = data.google_dns_managed_zone.public_zone.name
  type         = "A"
  ttl          = 300
  rrdatas      = [google_compute_global_address.website_ip.address]
}