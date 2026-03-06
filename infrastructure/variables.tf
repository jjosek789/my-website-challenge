variable "project_id" {
  description = "The GCP Project ID"
  type        = string
}

variable "region" {
  description = "The GCP region to deploy resources in"
  type        = string
  default     = "australia-southeast1"
}

variable "domain_name" {
  description = "The root domain name"
  type        = string
  default     = "jovaljose.info"
}