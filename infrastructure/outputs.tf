output "website_url" {
  description = "The public URL of the website"
  value       = "https://storage.googleapis.com/${google_storage_bucket.website_bucket.name}/index.html"
}