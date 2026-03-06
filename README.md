# Website Hosting on GCP

![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![Google Cloud](https://img.shields.io/badge/GoogleCloud-%234285F4.svg?style=for-the-badge&logo=google-cloud&logoColor=white)
![HTML5](https://img.shields.io/badge/html5-%23E34F26.svg?style=for-the-badge&logo=html5&logoColor=white)

This repository contains the Infrastructure as Code (IaC) to deploy a highly available, secure, and globally distributed static website on Google Cloud Platform (GCP).

While a simple Cloud Storage bucket can host static files, this project implements a production grade architecture utilizing an External Application Load Balancer, Google Cloud CDN, and Google-managed TLS certificates.



## Architecture Overview

1. **Google Cloud Storage (Backend) -** Hosts the `index.html` file.
2. **External Application Load Balancer -** Acts as the global entry point, providing anycast IP routing and terminating TLS.
3. **Google-Managed SSL Certificate -** Automatically provisions and renews TLS certificates for the apex domain (`jovaljose.info`) and `www` subdomain.
4. **Cloud DNS -** Manages the routing of the custom domain to the Load Balancer's global IP.

## Repository Structure

    ├── src/
    │   └── index.html             # The static website content
    ├── infrastructure/            # Terraform configurations
    │   ├── main.tf                
    │   ├── variables.tf           
    │   ├── outputs.tf             
    │   └── README.md              # Detailed IaC deployment guide
    ├── answers.md                 # Strategic and architectural documentation
    └── README.md                  # Project overview

## Quick Start
For detailed infrastructure deployment steps, please refer to the [Infrastructure README](./infrastructure/README.md).