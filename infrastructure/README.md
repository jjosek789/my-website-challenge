# Infrastructure Deployment Guide

This directory contains the Terraform configuration required to deploy the website's infrastructure to GCP.

## Prerequisites
* [Terraform](https://developer.hashicorp.com/terraform/downloads) (v5.0.0+)
* [Google Cloud CLI (`gcloud`)](https://cloud.google.com/sdk/docs/install) authenticated with a user or service account possessing `Owner` or `Editor` + `Storage Admin` + `Compute Admin` + `DNS Admin` roles.
* An existing Google Cloud DNS Managed Zone.

## Deployment Steps

1. **Initialize Terraform:**
   Downloads the required `hashicorp/google` provider.

       terraform init

2. **Plan the Deployment:**
   Review the resources to be created. Replace the project ID.

       terraform plan -var="project_id=YOUR_GCP_PROJECT_ID"

3. **Apply the Configuration:**
   Deploy the infrastructure.

       terraform apply -var="project_id=YOUR_GCP_PROJECT_ID"

## ⚠️ Important Note on SSL Provisioning Timing
Terraform will complete the deployment in ~2-5 minutes. However, the **Google-managed SSL certificate takes 15 to 30 minutes to provision**.
* Google's CA must wait for the new DNS `A` records to propagate globally and verify traffic routes to the Load Balancer.
* During this time, the HTTPS endpoints may return an `ERR_SSL_VERSION_OR_CIPHER_MISMATCH` warning. This is expected behavior.
* The immediate deployment can be verified via the direct storage bucket URL provided in the Terraform outputs.

## Cleanup
To destroy all resources and prevent ongoing charges:

    terraform destroy -var="project_id=YOUR_GCP_PROJECT_ID"