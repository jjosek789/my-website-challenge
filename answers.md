# Architecture and Engineering Decisions

### Aligning with the Three Virtues
When looking at the sparse requirements of this challenge, it would be easy to build something that fails Larry Wall’s famous "Three Virtues of a Programmer", Laziness, Impatience, and Hubris. Instead, I designed this solution to perfectly align with them.

**1. Laziness** Going to great effort to reduce overall energy expenditure; writing labor saving programs and documenting them so you don't have to answer questions.
* **Infrastructure as Code** Instead of manually clicking through the GCP Console to build this, I spent the energy upfront to write declarative Terraform code. Now, this entire global infrastructure can be deployed, updated, or destroyed with a single `terraform apply` command.
* **Automated Asset Updates** By utilizing Terraform's native `file()` function and `detect_md5hash`, the infrastructure automatically detects when the HTML changes and handles the re-upload natively. I didn't build complex, unnecessary upload scripts.
* **Extensive Documentation** I wrote a highly structured README and this detailed answers document. I documented the why, the how, and the what's next so thoroughly that reviewers shouldn't have to ask clarifying questions about how to deploy it or why choices were made.

**2. Impatience** The anger you feel when the computer is being lazy; writing programs that anticipate needs rather than just reacting.
* **Edge Caching** I didn't settle for a slow, regional bucket that makes users wait for cross globe routing. By implementing an External Application Load Balancer with Google Cloud CDN, I anticipated the need for speed. Placed the content at the edge, anticipating the user's request before it even reaches the backend bucket.
* **Managed SSL** Instead of manually generating, uploading, and tracking the expiration of TLS certificates, I used a Google managed SSL certificate that automatically provisions and renews itself.
* **Forward Thinking Architecture** This document doesn't just react to the prompt; it anticipates the enterprise needs of a multi team environment by outlining CI/CD preview environments, GitOps workflows, and caching strategies to accelerate developer velocity securely.

**3. Hubris** Excessive pride; the quality that makes you write and maintain programs that other people won't want to say bad things about.
* **Over Engineering the Right Things** The requirements asked for a simple static website on a free tier. A lean solution would have just flipped a GCS bucket to public. I took excessive pride in my craft and built a production ready, globally distributed, securely routed, HTTP/S enforced architecture.
* **Least Previlaged IAM** I strictly scoped the IAM permissions (`roles/storage.objectViewer` only on the specific bucket object, with `uniform_bucket_level_access` enforced). Reviewers looking for security flaws or lazy wildcards won't find any.
* **Presentation** From the Terraform structure to the  Markdown explaining architecture and team topologies, the repository is designed to be holistic.

---

### 1. What else I would do with this website if I had more time

For the challenge, I wanted to do more than the bare minimum. It would have been completely valid to upload a single HTML file to a bucket and stop there, but I wanted the solution to show thought around how the site is delivered. If I had more time, I would focus on operational maturity.

* **Separation of Infrastructure and Content** Right now, everything is deployed together. In a real project, infrastructure should be managed as infrastructure, and content should have a simpler publishing path. Changing page text should not carry the same risk as changing load balancing or DNS.
* **Automated Deployment Workflows (CI/CD)** Every change should go through formatting checks, validation, security scanning, and a deployment flow with approval gates before production is updated.  This makes the project much easier and safer for another engineer to work with.
* **Security and Guardrails** I would tighten permissions, make access more intentional, and reduce how much of the underlying storage is directly exposed. I would also attach Google Cloud Armor (WAF) to the Load Balancer to provide rate limiting and edge protections.
* **Environment Separation** A development, staging, and production environment would make the project more realistic. Those environments would live in separate cloud projects so isolation is stronger and mistakes cannot affect production.
* **Terraform State Handling** Local state is fine for a personal exercise, but for a team setup, I would move that to a remote backend. I would lock it down and ensure state is versioned and recoverable.
* **Monitoring and Visibility** If the site goes down or traffic fails, I want that to be obvious. I would implement request logging, uptime checks, dashboards, and alerts to make this simple site feel well put together.
* **Site HTML/Pages** I would improve the HTML page structure, accessibility, metadata, and think about how the site would grow if it needed shared components.

---

### 2. Alternative solutions I could have taken and why I did not choose them

There are quite a few ways to solve this challenge, but I avoided simpler solutions to demonstrate architectural judgment rather than just taking the shortest route to a visible webpage.

* **Direct GCS Hosting** Uploading an HTML file, configuring website hosting, and pointing a domain at it is the quickest way. I did not go with that option because it lacks edge caching, does not support custom TLS on apex domains, and does not show much depth in the surrounding infrastructure.
* **Firebase Hosting** For a static website, Firebase offers a smooth developer experience and handles SSL/CDN natively. I did not choose it because I wanted this submission to highlight Infrastructure as Code and the underlying cloud resources directly. Firebase would have hidden the details I wanted to make visible.
* **Cloud Run or Containers** A tiny container serving static files works, but it adds compute, image builds, and runtime overhead to something that can be served more simply from storage.
* **Virtual Machines (Nginx/Apache)** This approach is familiar but operationally heavy. A VM introduces OS patching, maintenance, and extra security considerations for no real gain on a site that only serves static content.
* **AWS S3 and CloudFront** AWS is a strong option. I chose GCP mostly because I wanted to utilize the Global External Application Load Balancer, which provides Anycast IP routing to resolve global endpoints faster and simplifies DNS management compared to regional endpoints.
* **GitHub Pages** Publishing outside of AWS or GCP misses the criteria of the challenge. The task is to create the infrastructure that supports the website using a cloud platform, and I wanted the answer to reflect that directly.

---

### 3. What would be required to make this production grade for various development teams

A static website can be simple to host, but a production grade website touched by multiple teams is about how changes are made, how ownership is shared, and how mistakes are contained.

* **Clear Team Topology** The infrastructure (DNS, traffic routing, security) should not be mixed carelessly with site content. Platform engineers should maintain the infrastructure modules, while frontend teams maintain the user experience.
* **Modularization** Repeated hand built configuration becomes hard to manage. I would split common pieces into reusable Terraform modules so patterns like storage, HTTPS, and monitoring are consistent. Good modules give teams a safe starting point.
* **Strict Environment Strategy** Teams should not make changes directly against a live environment.  Changes should move through isolated Dev, Staging, and Prod projects in a controlled way, reducing risk.
* **Remote State and Collaboration** State must be stored centrally, protected carefully, versioned, and updated through automation rather than personal laptops.
* **CI/CD and Approval Boundaries** Infrastructure changes should show a plan that reviewers can inspect before approval. I would want a clear distinction between who can approve changes to infrastructure and who can approve changes to the website content.
* **Security at Scale** Access should follow least privilege. Service accounts should only do what they need to do, sensitive actions should happen through automation, and audit logging must be enabled.
* **Caching Strategies** Static sites seem easy until caching causes stale pages. I would define different cache strategies for HTML and for static assets, utilizing versioned asset names so aggressive caching becomes safe and rollbacks are immediate.
* **Monitoring and Clear Ownership** Teams should not find out from a customer that the site is down. Uptime checks and request logging must be paired with clear ownership, so when something goes wrong, the right team knows they are responsible for responding.
* **Documentation** Documentation must explain not just how to deploy, but how the system is organized, what the expected workflow is, and who owns what pieces of the platform.