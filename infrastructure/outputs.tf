output "website_url_apex" {
  description = "The secure, public URL of the apex domain"
  value       = "https://${var.domain_name}"
}

output "website_url_www" {
  description = "The secure, public URL of the www subdomain"
  value       = "https://www.${var.domain_name}"
}

output "load_balancer_ip" {
  description = "The Global Static IP assigned to the Load Balancer"
  value       = google_compute_global_address.website_ip.address
}