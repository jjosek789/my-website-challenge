# ☁️ Cloud Static Website Provisioning (GCP & Terraform)

![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![Google Cloud](https://img.shields.io/badge/GoogleCloud-%234285F4.svg?style=for-the-badge&logo=google-cloud&logoColor=white)
![HTML5](https://img.shields.io/badge/html5-%23E34F26.svg?style=for-the-badge&logo=html5&logoColor=white)

This repository contains the Infrastructure as Code (IaC) and source files to automatically deploy a static website to Google Cloud Platform (GCP). It was built as a demonstration of cloud-native deployment practices, emphasizing simplicity, automation, and reproducibility.

## 🏗️ Architecture Overview

The infrastructure relies on Google Cloud Storage (GCS) configured for static website hosting.

1. **GCS Bucket:** A globally unique bucket is provisioned.
2. **IAM Binding:** The bucket is configured with `roles/storage.objectViewer` assigned to `allUsers` to allow public read access.
3. **Object Upload:** The `index.html` file is uploaded directly via Terraform.

*(Note: For an explanation of how to scale this into a production-grade architecture with Load Balancing and CDN caching, please refer to [answers.md](./answers.md)).*

## 📂 Repository Structure

    ├── src/
    │   └── index.html             # The static website content
    ├── infrastructure/
    │   ├── main.tf                # Core resource definitions (Bucket, IAM, Object)
    │   ├── variables.tf           # Input variables (Project ID, Region)
    │   └── outputs.tf             # Outputs (Public Website URL)
    ├── answers.md                 # Detailed responses to the challenge requirements
    └── README.md                  # Project documentation

## 🛠️ Prerequisites

To deploy this project, you will need:
* A [Google Cloud Platform](https://console.cloud.google.com/) account and an active Project.
* [Google Cloud CLI (`gcloud`)](https://cloud.google.com/sdk/docs/install) installed and authenticated.
* [Terraform](https://developer.hashicorp.com/terraform/downloads) (v1.0.0+) installed on your local machine.

## 🚀 Deployment Guide

### 1. Authenticate with Google Cloud
Ensure your local environment is authenticated to communicate with your GCP project:

    gcloud auth application-default login

### 2. Initialize the Working Directory
Navigate to the infrastructure directory and initialize Terraform. This will download the necessary GCP and Random providers.

    cd infrastructure
    terraform init

### 3. Review the Deployment Plan
It is best practice to review what Terraform intends to build before applying. Replace `YOUR_GCP_PROJECT_ID` with your actual project ID.

    terraform plan -var="project_id=YOUR_GCP_PROJECT_ID"

### 4. Apply the Infrastructure
Deploy the resources to GCP. You will be prompted to type `yes` to confirm.

    terraform apply -var="project_id=YOUR_GCP_PROJECT_ID"

### 5. Access the Website
Once the deployment is complete, Terraform will output the public URL of your new website. It will look something like this:

    Outputs:
    website_url = "https://storage.googleapis.com/static-web-1a2b3c4d/index.html"

Click the link to verify the deployment!

## 🧹 Teardown & Cleanup

To avoid incurring any unnecessary charges on your GCP account, you can destroy all resources created by this project with a single command:

    terraform destroy -var="project_id=YOUR_GCP_PROJECT_ID"

---
*For the strategic thinking, alternative solutions, and scaling plans associated with this challenge, please read [answers.md](./answers.md).*